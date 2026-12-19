// ignore_for_file: prefer_initializing_formals
import 'dart:async';
import 'dart:math';

import 'package:axiom_client/axiom_client.dart' as api;
// ignore: deprecated_member_use
import 'package:flutter/foundation.dart';

import '../live/gs1.dart';

/// Where one scanned code stands with the server. The on-camera label is
/// always the local reading; this is the separate, slower server answer.
enum LookupState {
  /// Sent; waiting for the server.
  pending,

  /// The server could not be reached. The same request will be retried.
  offline,

  /// Not sent: nobody is signed in, so only the local reading exists.
  signedOut,

  /// The server refused the request; it will not be retried.
  refused,

  /// The server's answer is here.
  resolved,
}

/// Why a server call failed, as the lookup needs to know it.
class ScanCallError implements Exception {
  const ScanCallError.offline() : kind = 'offline', message = null;
  const ScanCallError.signedOut() : kind = 'sign_in', message = null;
  const ScanCallError.refused(this.message) : kind = 'refused';

  final String kind;
  final String? message;
}

/// The two server calls, behind a port so the rules can be tested.
abstract class ScanGateway {
  Future<api.ScanResolution> resolve(
    String requestId,
    String rawPayload,
    String format,
    DateTime scannedAt,
  );

  Future<api.ScanResolution> confirm(int observationId);
}

class ServerpodScanGateway implements ScanGateway {
  ServerpodScanGateway(this.client);

  final api.Client client;

  @override
  Future<api.ScanResolution> resolve(
    String requestId,
    String rawPayload,
    String format,
    DateTime scannedAt,
  ) => _call(
    () => client.scan.resolveScan(requestId, rawPayload, format, scannedAt),
  );

  @override
  Future<api.ScanResolution> confirm(int observationId) =>
      _call(() => client.scan.confirmObservation(observationId));

  Future<T> _call<T>(Future<T> Function() send) async {
    try {
      return await send().timeout(const Duration(seconds: 20));
    } on api.ScanFailure catch (failure) {
      throw ScanCallError.refused(failure.message);
    } on api.ServerpodClientUnauthorized {
      throw const ScanCallError.signedOut();
    } on api.ServerpodClientForbidden {
      throw const ScanCallError.signedOut();
    } on api.ServerpodClientBadRequest {
      throw const ScanCallError.refused(
        'The server could not read this request. Update the app.',
      );
    } on TimeoutException {
      throw const ScanCallError.offline();
    } catch (_) {
      throw const ScanCallError.offline();
    }
  }
}

/// One physical scan and what the server has said about it.
class LookupEntry {
  LookupEntry._(this.key, this.rawValue, this.format, this.requestId, this.at);

  final String key;
  final String rawValue;
  final CodeFormat format;

  /// Generated once for this scan and reused on every retry, so the server
  /// stores it once however many times it is sent.
  final String requestId;
  final DateTime at;

  LookupState state = LookupState.pending;
  api.ScanResolution? resolution;
  String? message;
  int attempts = 0;
  bool confirming = false;
  Timer? _retry;

  bool get confirmed => resolution?.status == 'confirmed';

  bool get canConfirm =>
      state == LookupState.resolved &&
      !confirmed &&
      !confirming &&
      resolution?.classification != 'invalid';
}

/// Sends each newly seen code to the server once and keeps the answers.
///
/// The scanner reports the same code many times a second. A code already
/// known in this run is never sent again: that is the duplicate guard on
/// this side. A dropped connection is retried with the same request ID, the
/// guard on the server side. Nothing is ever confirmed without [confirm],
/// which only an explicit user action calls.
class ScanLookup extends ChangeNotifier {
  ScanLookup({
    required ScanGateway? Function() gateway,
    required bool Function() signedIn,
    String Function()? newRequestId,
    DateTime Function()? clock,
    this.retryDelays = const [
      Duration(seconds: 2),
      Duration(seconds: 5),
      Duration(seconds: 15),
    ],
  }) : _gateway = gateway,
       _signedIn = signedIn,
       _newRequestId = newRequestId ?? _randomRequestId,
       _clock = clock ?? DateTime.now;

  final ScanGateway? Function() _gateway;
  final bool Function() _signedIn;
  final String Function() _newRequestId;
  final DateTime Function() _clock;

  /// Waits before each automatic retry. After the last one, the entry stays
  /// offline until [retry] is called.
  final List<Duration> retryDelays;

  final Map<String, LookupEntry> _entries = {};
  bool _disposed = false;

  static String keyFor(String rawValue, CodeFormat format) =>
      '${format.name}|$rawValue';

  LookupEntry? entryFor(String rawValue, CodeFormat format) =>
      _entries[keyFor(rawValue, format)];

  /// Counts every server request made, retries included. For tests.
  int requests = 0;

  /// Called for every detection. Sends only codes not yet seen.
  void observe(String rawValue, CodeFormat format) {
    if (_disposed || rawValue.isEmpty) return;
    final key = keyFor(rawValue, format);
    final existing = _entries[key];
    if (existing != null) {
      // A code seen while signed out is sent once someone signs in.
      if (existing.state == LookupState.signedOut && _canSend) {
        unawaited(_send(existing));
      }
      return;
    }
    final entry = LookupEntry._(
      key,
      rawValue,
      format,
      _newRequestId(),
      _clock().toUtc(),
    );
    _entries[key] = entry;
    if (!_canSend) {
      entry.state = LookupState.signedOut;
      notifyListeners();
      return;
    }
    unawaited(_send(entry));
  }

  bool get _canSend => _gateway() != null && _signedIn();

  /// Sends again now, with the same request ID.
  Future<void> retry(LookupEntry entry) async {
    if (entry.state == LookupState.resolved ||
        entry.state == LookupState.pending) {
      return;
    }
    entry._retry?.cancel();
    if (!_canSend) {
      entry.state = LookupState.signedOut;
      notifyListeners();
      return;
    }
    await _send(entry);
  }

  Future<void> _send(LookupEntry entry) async {
    final gateway = _gateway();
    if (gateway == null) return;
    entry
      ..state = LookupState.pending
      ..message = null
      ..attempts += 1;
    requests += 1;
    notifyListeners();
    try {
      final result = await gateway.resolve(
        entry.requestId,
        entry.rawValue,
        entry.format.name,
        entry.at,
      );
      if (_disposed) return;
      entry
        ..resolution = result
        ..state = LookupState.resolved;
    } on ScanCallError catch (error) {
      if (_disposed) return;
      switch (error.kind) {
        case 'sign_in':
          entry.state = LookupState.signedOut;
        case 'refused':
          entry
            ..state = LookupState.refused
            ..message = error.message;
        default:
          entry.state = LookupState.offline;
          final next = entry.attempts - 1;
          if (next < retryDelays.length) {
            entry._retry = Timer(retryDelays[next], () {
              if (!_disposed && entry.state == LookupState.offline) {
                unawaited(_send(entry));
              }
            });
          }
      }
    }
    if (!_disposed) notifyListeners();
  }

  /// Confirms the observation. Call only from an explicit user action.
  Future<void> confirm(LookupEntry entry) async {
    final gateway = _gateway();
    final resolution = entry.resolution;
    if (gateway == null || resolution == null || !entry.canConfirm) return;
    entry
      ..confirming = true
      ..message = null;
    notifyListeners();
    try {
      entry.resolution = await gateway.confirm(resolution.observationId);
    } on ScanCallError catch (error) {
      entry.message = switch (error.kind) {
        'sign_in' => 'Sign in again to confirm this observation.',
        'refused' => error.message,
        _ =>
          'The server could not be reached. Nothing was confirmed; try '
              'again.',
      };
    } finally {
      entry.confirming = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    for (final entry in _entries.values) {
      entry._retry?.cancel();
    }
    super.dispose();
  }
}

String _randomRequestId() {
  final random = Random.secure();
  final buffer = StringBuffer('scan-');
  for (var i = 0; i < 16; i++) {
    buffer.write(random.nextInt(256).toRadixString(16).padLeft(2, '0'));
  }
  return buffer.toString();
}
