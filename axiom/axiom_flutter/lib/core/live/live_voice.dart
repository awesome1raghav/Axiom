import 'dart:async';
import 'dart:convert';

// ignore: deprecated_member_use
import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import 'media/mic_source.dart';
import 'media/pcm_player.dart';

/// The Live API model. Overridable at build time; the current documented
/// native-audio model is the default.
const String defaultLiveModel = String.fromEnvironment(
  'AXIOM_LIVE_MODEL',
  defaultValue: 'gemini-live-1',
);

const String _endpoint =
    'wss://generativelanguage.googleapis.com/ws/'
    'google.ai.generativelanguage.v1beta.GenerativeService.BidiGenerateContent';

/// What spoken guidance is allowed to say. The model sees sampled camera
/// frames, the user's voice and the code readings the app verified. It is
/// told, in terms, what those cannot establish.
const String liveGuidanceInstruction = '''
You are AXIOM's live guidance voice. You see sampled frames from the user's
camera and hear the user. You may also receive "Readings", which the app
decoded from barcodes and verified. Those readings are the only source of
product numbers, lots and dates.

Rules:
- Describe only what is visible in the current frame or stated in the
  readings. Say when you cannot see something clearly.
- Never infer an expiry date, batch or product identity from appearance.
  If no reading carries a date, say the date is unknown.
- Never claim a product is safe, fit for use or "good to go", that a
  machine is healthy, or that a hidden assembly is correct. A barcode or an
  exterior view cannot establish any of these.
- If a reading says a date has passed, state that plainly and suggest the
  user checks it against their own procedure.
- Keep spoken answers short: one to three sentences unless asked for more.
''';

enum VoicePhase {
  /// No key: spoken guidance cannot start. Scanning is unaffected.
  unconfigured,
  idle,
  connecting,
  live,
  reconnecting,
  error,
}

@immutable
class VoiceStatus {
  const VoiceStatus({
    required this.phase,
    this.muted = false,
    this.speaking = false,
    this.caption = '',
    this.heard = '',
    this.message,
    this.framesSent = 0,
  });

  final VoicePhase phase;
  final bool muted;

  /// The model's voice is playing.
  final bool speaking;

  /// What the model is saying, from its own transcript.
  final String caption;

  /// What the model heard the user say.
  final String heard;

  /// A plain-language reason for an error, or a note about the session.
  final String? message;

  final int framesSent;

  bool get isActive =>
      phase == VoicePhase.connecting ||
      phase == VoicePhase.live ||
      phase == VoicePhase.reconnecting;

  VoiceStatus copyWith({
    VoicePhase? phase,
    bool? muted,
    bool? speaking,
    String? caption,
    String? heard,
    String? message,
    bool clearMessage = false,
    int? framesSent,
  }) => VoiceStatus(
    phase: phase ?? this.phase,
    muted: muted ?? this.muted,
    speaking: speaking ?? this.speaking,
    caption: caption ?? this.caption,
    heard: heard ?? this.heard,
    message: clearMessage ? null : (message ?? this.message),
    framesSent: framesSent ?? this.framesSent,
  );
}

/// The socket, narrowed to what the session uses, so the protocol can be
/// tested without a network.
abstract interface class LiveTransport {
  Future<void> get ready;
  Stream<dynamic> get stream;
  void send(String text);
  Future<void> close();
  int? get closeCode;
  String? get closeReason;
}

typedef ChannelFactory = LiveTransport Function(Uri uri);

/// How a session authenticates. A server-issued token is preferred: the
/// long-lived key stays on the AXIOM server. A key typed into Settings is
/// a development fallback that lives only in this app run.
@immutable
class LiveCredential {
  const LiveCredential.token(String this.token) : apiKey = null;
  const LiveCredential.key(String this.apiKey) : token = null;

  final String? token;
  final String? apiKey;

  bool get isToken => token != null;
}

/// Thrown by a credential source with a reason the user can act on.
class LiveCredentialUnavailable implements Exception {
  const LiveCredentialUnavailable(this.message);
  final String message;
}

/// A function the model may call. The app answers each call.
typedef ToolHandler =
    Future<Map<String, Object?>> Function(
      String name,
      Map<String, dynamic> args,
    );

const String _constrainedEndpoint =
    'wss://generativelanguage.googleapis.com/ws/'
    'google.ai.generativelanguage.v1beta.GenerativeService.'
    'BidiGenerateContentConstrained';

class _WebSocketTransport implements LiveTransport {
  _WebSocketTransport(Uri uri) : _channel = WebSocketChannel.connect(uri);

  final WebSocketChannel _channel;

  @override
  Future<void> get ready => _channel.ready;
  @override
  Stream<dynamic> get stream => _channel.stream;
  @override
  void send(String text) => _channel.sink.add(text);
  @override
  Future<void> close() => _channel.sink.close();
  @override
  int? get closeCode => _channel.closeCode;
  @override
  String? get closeReason => _channel.closeReason;
}

/// One spoken guidance session over the Gemini Live API.
///
/// It owns the socket, the microphone stream and audio playback. It never
/// opens a camera: frames are offered to it by whoever owns the camera, and
/// only the newest one is kept. Stopping or reconnecting therefore never
/// starts a second camera session.
class LiveVoiceSession {
  LiveVoiceSession({
    this.apiKey = '',
    this.credentials,
    this.tools = const [],
    this.onToolCall,
    this.model = defaultLiveModel,
    ChannelFactory? channelFactory,
    MicSource? mic,
    PcmPlayer? player,
    this.instruction = liveGuidanceInstruction,
    this.frameInterval = const Duration(seconds: 1),
    this.frameMaxAge = const Duration(milliseconds: 1500),
    this.maxReconnects = 3,
    DateTime Function()? clock,
  }) : _channelFactory = channelFactory ?? _WebSocketTransport.new,
       _mic = mic ?? RecordMicSource(),
       _player = player ?? createPcmPlayer(),
       _clock = clock ?? DateTime.now,
       status = ValueNotifier(
         VoiceStatus(
           phase: apiKey.trim().isEmpty && credentials == null
               ? VoicePhase.unconfigured
               : VoicePhase.idle,
           message: apiKey.trim().isEmpty && credentials == null
               ? 'Spoken guidance needs a Google Gemini key. Add one in '
                     'Settings → AI services. Scanning works without it.'
               : null,
         ),
       );

  final String apiKey;

  /// Fetched before every connection (tokens are single-use). Takes
  /// precedence over [apiKey].
  final Future<LiveCredential> Function()? credentials;

  /// Function declarations offered to the model, and the app's handler.
  final List<Map<String, Object?>> tools;
  final ToolHandler? onToolCall;

  final String model;
  final String instruction;

  /// The Live API accepts at most one frame a second.
  final Duration frameInterval;

  /// A frame older than this is dropped rather than sent late.
  final Duration frameMaxAge;
  final int maxReconnects;

  final ChannelFactory _channelFactory;
  final MicSource _mic;
  final PcmPlayer _player;
  final DateTime Function() _clock;

  final ValueNotifier<VoiceStatus> status;

  LiveTransport? _channel;
  StreamSubscription<dynamic>? _incoming;
  StreamSubscription<Uint8List>? _micStream;
  Timer? _framePump;
  Timer? _speakingTick;
  Timer? _retry;

  /// Bumped on every connect and on stop, so callbacks from an old socket
  /// can never act on a newer session.
  int _generation = 0;
  bool _userStopped = true;
  bool _setupDone = false;
  int _reconnects = 0;
  String? _resumeHandle;

  /// The newest frame not yet sent. A single slot: offering a frame
  /// replaces the previous one, so the queue can never grow.
  ({String jpegBase64, DateTime at, String mimeType})? _pendingFrame;
  String _lastContext = '';
  String? _pendingContext;

  VoiceStatus get _now => status.value;
  void _set(VoiceStatus value) => status.value = value;

  bool get _configured => apiKey.trim().isNotEmpty || credentials != null;

  /// True while the model is producing or playing a reply. A new
  /// clientContent turn would cut it off, so checks wait for this.
  bool get busy => _turnActive || _player.isPlaying;
  bool _turnActive = false;

  /// Set when the app cuts the model off: the rest of that reply's audio is
  /// dropped instead of played.
  bool _dropAudio = false;

  /// While true, the periodic frame pump sends nothing, so the last frame
  /// the model received is the one a check is about.
  bool holdFrames = false;

  /// While true, neither microphone audio nor frames leave the device; the
  /// connection stays open.
  bool _paused = false;
  bool get paused => _paused;
  set paused(bool value) {
    if (_paused == value) return;
    _paused = value;
    if (value) {
      _pendingFrame = null;
      unawaited(interruptSpeech());
    } else {
      _flushContext();
    }
  }

  /// Credential in use: 'server token' or 'development key'.
  String? credentialSource;

  /// Starts listening and talking. Call from the Start tap: playback must
  /// be prepared inside a user gesture on the web.
  Future<void> start() async {
    if (!_configured || _now.isActive) return;
    final starting = ++_generation;
    _set(_now.copyWith(phase: VoicePhase.connecting, clearMessage: true));
    _userStopped = false;
    _reconnects = 0;
    _resumeHandle = null;
    try {
      await _player.prepare();
    } catch (_) {
      // Playback may still come up on the first chunk; the session goes on.
    }
    if (starting != _generation || _userStopped) return;
    final bool allowed;
    try {
      allowed = await _mic.requestPermission();
    } catch (_) {
      if (starting != _generation || _userStopped) return;
      _userStopped = true;
      _set(
        _now.copyWith(
          phase: VoicePhase.error,
          message:
              'The microphone could not be opened. Check its permission and try again. Labels keep working.',
        ),
      );
      return;
    }
    if (starting != _generation || _userStopped) return;
    if (!allowed) {
      _set(
        _now.copyWith(
          phase: VoicePhase.error,
          message:
              'The microphone was not allowed. Labels keep working; allow '
              'the microphone to talk to AXIOM.',
        ),
      );
      _userStopped = true;
      return;
    }
    await _connect();
  }

  Future<void> stop() async {
    _userStopped = true;
    _generation++;
    _retry?.cancel();
    await _teardown();
    _set(
      VoiceStatus(
        phase: _configured ? VoicePhase.idle : VoicePhase.unconfigured,
        muted: _now.muted,
      ),
    );
  }

  void setMuted(bool muted) => _set(_now.copyWith(muted: muted));

  /// Push-to-talk release: tells the model the user's audio has paused, so
  /// it answers now instead of waiting for silence it will never hear.
  void endUserTurn() {
    if (_now.phase != VoicePhase.live) return;
    _send({
      'realtimeInput': {'audioStreamEnd': true},
    });
  }

  /// Offers the newest camera frame. Only the latest is kept; it is sent on
  /// the next tick if it is still fresh, and dropped otherwise.
  void offerFrame(String data, {DateTime? at, String mimeType = 'image/jpeg'}) {
    if (!_now.isActive) return;
    _pendingFrame = (jpegBase64: data, at: at ?? _clock(), mimeType: mimeType);
  }

  /// Sends one frame right now (for a check), bypassing the pump. Returns
  /// false when the session is not live.
  bool sendFrameNow(String data, {String mimeType = 'image/jpeg'}) {
    if (_now.phase != VoicePhase.live || paused) return false;
    _pendingFrame = null;
    _send({
      'realtimeInput': {
        'video': {'data': data, 'mimeType': mimeType},
      },
    });
    _set(_now.copyWith(framesSent: _now.framesSent + 1));
    return true;
  }

  /// Sends a complete user turn, which makes the model respond. It cuts off
  /// any reply in progress, so callers check [busy] first unless that is
  /// the intent.
  bool sendTurn(String text) {
    if (_now.phase != VoicePhase.live || paused) return false;
    _send({
      'clientContent': {
        'turns': [
          {
            'role': 'user',
            'parts': [
              {'text': text},
            ],
          },
        ],
        'turnComplete': true,
      },
    });
    return true;
  }

  /// Silences what is being said now and drops the rest of that reply.
  ///
  /// With [dropRest] false only what is already queued is cut, so a reply
  /// the model is about to continue (after a tool response) still plays.
  Future<void> interruptSpeech({bool dropRest = true}) async {
    if (_turnActive && dropRest) _dropAudio = true;
    await _player.clear();
    _set(_now.copyWith(speaking: false, caption: ''));
  }

  Future<void> _answerTool(int generation, Map<dynamic, dynamic> call) async {
    final id = call['id'];
    final name = call['name'];
    final args = call['args'];
    if (name is! String) return;
    Map<String, Object?> result;
    try {
      result = onToolCall == null
          ? {'error': 'No handler.'}
          : await onToolCall!(
              name,
              args is Map ? Map<String, dynamic>.from(args) : const {},
            );
    } catch (_) {
      result = {'error': 'The app could not process this call.'};
    }
    if (generation != _generation) return;
    _send({
      'toolResponse': {
        'functionResponses': [
          {
            'id': ?id,
            'name': name,
            'response': result,
          },
        ],
      },
    });
  }

  /// Tells the model which verified readings are in view. Sent only when it
  /// changes, as context that does not by itself prompt a reply.
  void updateReadings(String summary) {
    if (summary == _lastContext) return;
    _lastContext = summary;
    _pendingContext = summary;
    if (_now.phase == VoicePhase.live) _flushContext();
  }

  Future<void> dispose() async {
    await stop();
    await _player.close();
    await _mic.dispose();
    status.dispose();
  }

  // ---------------------------------------------------------------- socket

  Future<void> _connect() async {
    final generation = ++_generation;
    _setupDone = false;
    _set(
      _now.copyWith(
        phase: _reconnects == 0
            ? VoicePhase.connecting
            : VoicePhase.reconnecting,
        clearMessage: true,
      ),
    );

    final LiveTransport channel;
    try {
      final LiveCredential credential;
      try {
        credential = credentials != null
            ? await credentials!()
            : LiveCredential.key(apiKey.trim());
      } on LiveCredentialUnavailable catch (error) {
        if (generation != _generation) return;
        _userStopped = true;
        _set(_now.copyWith(phase: VoicePhase.error, message: error.message));
        return;
      }
      if (generation != _generation) return;
      credentialSource = credential.isToken
          ? 'server token'
          : 'development key';
      channel = _channelFactory(
        Uri.parse(
          credential.isToken
              ? '$_constrainedEndpoint?access_token='
                    '${Uri.encodeQueryComponent(credential.token!)}'
              : '$_endpoint?key='
                    '${Uri.encodeQueryComponent(credential.apiKey!)}',
        ),
      );
      _channel = channel;
      await channel.ready;
    } catch (_) {
      if (generation != _generation) return;
      await _onClosed(generation, null, 'Could not reach the Live service.');
      return;
    }
    if (generation != _generation) {
      await channel.close();
      return;
    }

    _incoming = channel.stream.listen(
      (data) => _onMessage(generation, data),
      onError: (Object _) =>
          _onClosed(generation, null, 'The Live connection failed.'),
      onDone: () => _onClosed(
        generation,
        channel.closeCode,
        channel.closeReason,
      ),
      cancelOnError: true,
    );

    _send({
      'setup': {
        'model': 'models/$model',
        'generationConfig': {
          'responseModalities': ['AUDIO'],
        },
        'systemInstruction': {
          'parts': [
            {'text': instruction},
          ],
        },
        'inputAudioTranscription': <String, Object>{},
        'outputAudioTranscription': <String, Object>{},
        if (tools.isNotEmpty)
          'tools': [
            {'functionDeclarations': tools},
          ],
        'contextWindowCompression': {'slidingWindow': <String, Object>{}},
        'sessionResumption': {
          if (_resumeHandle != null) 'handle': _resumeHandle,
        },
      },
    });
  }

  Future<void> _onMessage(int generation, dynamic data) async {
    if (generation != _generation) return;
    final Map<String, dynamic> message;
    try {
      final text = data is String
          ? data
          : utf8.decode(data is Uint8List ? data : List<int>.from(data));
      message = jsonDecode(text) as Map<String, dynamic>;
    } catch (_) {
      return;
    }

    if (message.containsKey('setupComplete')) {
      _setupDone = true;
      _reconnects = 0;
      _set(_now.copyWith(phase: VoicePhase.live, clearMessage: true));
      await _startMic(generation);
      if (generation != _generation || _userStopped) return;
      _startFramePump(generation);
      _pendingContext ??= _lastContext.isEmpty ? null : _lastContext;
      _flushContext();
      return;
    }

    final resumption = message['sessionResumptionUpdate'];
    if (resumption is Map && resumption['resumable'] == true) {
      final handle = resumption['newHandle'];
      if (handle is String && handle.isNotEmpty) _resumeHandle = handle;
    }

    if (message.containsKey('goAway')) {
      // The server is about to close this connection: reconnect now,
      // resuming the same conversation where possible.
      await _reconnect(generation, 'Reconnecting to keep the session going.');
      return;
    }

    final toolCall = message['toolCall'];
    if (toolCall is Map && toolCall['functionCalls'] is List) {
      for (final call in toolCall['functionCalls'] as List) {
        if (call is Map) unawaited(_answerTool(generation, call));
      }
      return;
    }

    final content = message['serverContent'];
    if (content is! Map) return;

    if (content['interrupted'] == true) {
      _turnActive = false;
      _dropAudio = false;
      await _player.clear();
      _set(_now.copyWith(speaking: false, caption: ''));
    }

    final input = content['inputTranscription'];
    if (input is Map && input['text'] is String) {
      _set(_now.copyWith(heard: input['text'] as String));
    }
    final output = content['outputTranscription'];
    if (output is Map && output['text'] is String) {
      _set(_now.copyWith(caption: _now.caption + (output['text'] as String)));
    }

    final turn = content['modelTurn'];
    if (turn is Map && turn['parts'] is List) {
      for (final part in turn['parts'] as List) {
        if (part is! Map) continue;
        final inline = part['inlineData'];
        if (inline is! Map) continue;
        final mime = inline['mimeType'];
        final payload = inline['data'];
        if (mime is String &&
            mime.startsWith('audio/pcm') &&
            payload is String) {
          _turnActive = true;
          if (_dropAudio || paused) continue;
          _player.add(base64Decode(payload));
          _markSpeaking();
        }
      }
    }

    if (content['turnComplete'] == true ||
        content['generationComplete'] == true) {
      _turnActive = false;
      _dropAudio = false;
    }

    if (content['turnComplete'] == true) {
      // Keep the caption on screen until the next reply starts.
      _pendingCaptionReset = true;
    } else if (_pendingCaptionReset && turn != null) {
      _pendingCaptionReset = false;
      _set(_now.copyWith(caption: ''));
    }
  }

  bool _pendingCaptionReset = false;

  void _markSpeaking() {
    if (!_now.speaking) _set(_now.copyWith(speaking: true));
    _speakingTick ??= Timer.periodic(const Duration(milliseconds: 250), (t) {
      if (!_player.isPlaying) {
        t.cancel();
        _speakingTick = null;
        if (_now.speaking) _set(_now.copyWith(speaking: false));
      }
    });
  }

  Future<void> _onClosed(int generation, int? code, String? reason) async {
    if (generation != _generation) return;
    if (_userStopped) return;

    // A refusal during setup is a configuration problem: retrying would
    // only repeat it.
    final refused = !_setupDone && (code == 1007 || code == 1008);
    if (refused || _reconnects >= maxReconnects) {
      await _teardown();
      _userStopped = true;
      _set(
        _now.copyWith(
          phase: VoicePhase.error,
          speaking: false,
          message: refused
              ? 'The Live service refused the session'
                    '${reason == null || reason.isEmpty ? '' : ': $reason'}. '
                    'Check the Gemini key and that model "$model" is '
                    'available to it.'
              : 'Spoken guidance disconnected and could not reconnect. '
                    'Press Start to try again. Labels keep working.',
        ),
      );
      return;
    }
    await _reconnect(generation, reason);
  }

  Future<void> _reconnect(int generation, String? note) async {
    if (generation != _generation || _userStopped) return;
    _reconnects++;
    _generation++;
    await _teardown(keepPlayer: true);
    _set(
      _now.copyWith(
        phase: VoicePhase.reconnecting,
        speaking: false,
        message: note,
      ),
    );
    final delay = Duration(milliseconds: 500 * (1 << (_reconnects - 1)));
    _retry = Timer(delay, () {
      if (!_userStopped) _connect();
    });
  }

  Future<void> _teardown({bool keepPlayer = false}) async {
    _turnActive = false;
    _dropAudio = false;
    holdFrames = false;
    _framePump?.cancel();
    _framePump = null;
    _speakingTick?.cancel();
    _speakingTick = null;
    _pendingFrame = null;
    await _micStream?.cancel();
    _micStream = null;
    try {
      await _mic.stop();
    } catch (_) {}
    await _incoming?.cancel();
    _incoming = null;
    final channel = _channel;
    _channel = null;
    try {
      await channel?.close();
    } catch (_) {}
    if (!keepPlayer) await _player.clear();
  }

  // ----------------------------------------------------------------- input

  Future<void> _startMic(int generation) async {
    await _micStream?.cancel();
    try {
      final stream = await _mic.start();
      if (generation != _generation) {
        await _mic.stop();
        return;
      }
      _micStream = stream.listen((chunk) {
        if (generation != _generation) return;
        if (_now.muted || paused || _now.phase != VoicePhase.live) return;
        _send({
          'realtimeInput': {
            'audio': {
              'data': base64Encode(chunk),
              'mimeType': 'audio/pcm;rate=${RecordMicSource.sampleRate}',
            },
          },
        });
      });
    } catch (_) {
      _set(
        _now.copyWith(
          message:
              'The microphone could not start. AXIOM can still describe the '
              'frame, but cannot hear you.',
        ),
      );
    }
  }

  void _startFramePump(int generation) {
    _framePump?.cancel();
    _framePump = Timer.periodic(frameInterval, (_) {
      if (generation != _generation || _now.phase != VoicePhase.live) return;
      if (holdFrames || paused) return;
      final frame = _pendingFrame;
      _pendingFrame = null;
      if (frame == null) return;
      if (_clock().difference(frame.at) > frameMaxAge) return;
      _send({
        'realtimeInput': {
          'video': {'data': frame.jpegBase64, 'mimeType': frame.mimeType},
        },
      });
      _set(_now.copyWith(framesSent: _now.framesSent + 1));
    });
  }

  void _flushContext() {
    final context = _pendingContext;
    if (context == null || _now.phase != VoicePhase.live || paused) return;
    _pendingContext = null;
    _send({
      'clientContent': {
        'turns': [
          {
            'role': 'user',
            'parts': [
              {'text': 'Readings now in view (verified by the app):\n$context'},
            ],
          },
        ],
        'turnComplete': false,
      },
    });
  }

  void _send(Map<String, Object?> message) {
    final channel = _channel;
    if (channel == null) return;
    try {
      channel.send(jsonEncode(message));
    } catch (_) {
      // The close handler deals with a dead socket.
    }
  }
}
