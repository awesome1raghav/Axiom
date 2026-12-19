import 'dart:convert';
import 'dart:io';
import 'package:cryptography/cryptography.dart';
import 'package:serverpod/serverpod.dart';
import 'generated/protocol.dart';

/// Account-owned credentials. Only authenticated server requests decrypt them.
/// The encryption key is held separately in Serverpod passwords, never in DB.
class ProviderKeyVault {
  static const providers = {'gemini', 'groq', 'serpapi'};
  static String owner(Session session) {
    final id = session.authenticated?.userIdentifier;
    if (id == null) throw AssistFailure(code: 'sign_in');
    return id;
  }

  static void validate(String provider) {
    if (!providers.contains(provider)) throw AssistFailure(code: 'invalid');
  }

  static String? _master(Session session) =>
      session.passwords['providerVaultKey'] ??
      Platform.environment['PROVIDER_VAULT_KEY'];
  static Future<String> seal(
    String master,
    String owner,
    String provider,
    String value,
  ) async {
    final bytes = base64Decode(master);
    if (bytes.length != 32) {
      throw const FormatException('Invalid vault configuration');
    }
    final box = await AesGcm.with256bits().encrypt(
      utf8.encode(value),
      secretKey: SecretKey(bytes),
      aad: utf8.encode('axiom-provider-v1:$owner:$provider'),
    );
    return 'v1:${base64Encode(box.concatenation())}';
  }

  static Future<String> open(
    String master,
    String owner,
    String provider,
    String value,
  ) async {
    if (!value.startsWith('v1:')) {
      throw const FormatException('Invalid vault record');
    }
    final cipher = AesGcm.with256bits();
    final bytes = base64Decode(master);
    if (bytes.length != 32) {
      throw const FormatException('Invalid vault configuration');
    }
    final box = SecretBox.fromConcatenation(
      base64Decode(value.substring(3)),
      nonceLength: cipher.nonceLength,
      macLength: cipher.macAlgorithm.macLength,
    );
    return utf8.decode(
      await cipher.decrypt(
        box,
        secretKey: SecretKey(bytes),
        aad: utf8.encode('axiom-provider-v1:$owner:$provider'),
      ),
    );
  }

  static String master(Session session) {
    final value = _master(session);
    if (value == null) throw AssistFailure(code: 'vault_config');
    try {
      if (base64Decode(value).length == 32) return value;
    } catch (_) {}
    throw AssistFailure(code: 'vault_config');
  }

  static Future<ProviderConnections> status(Session session) async {
    final id = owner(session);
    final rows = await StoredProviderKey.db.find(
      session,
      where: (r) => r.owner.equals(id),
      orderByList: (r) => [r.selectedAt.desc(), r.updatedAt.desc()],
    );
    final llms = rows.where((r) => r.provider != 'serpapi').toList();
    // Null selection timestamps must not outrank explicit selections.
    llms.sort(
      (a, b) =>
          (b.selectedAt ?? b.updatedAt).compareTo(a.selectedAt ?? a.updatedAt),
    );
    bool ready;
    try {
      master(session);
      ready = true;
    } catch (_) {
      ready = false;
    }
    return ProviderConnections(
      providers: rows.map((r) => r.provider).toList(),
      textProvider: llms.firstOrNull?.provider ?? 'gemini',
      vaultReady: ready,
    );
  }

  static Future<void> save(Session session, String provider, String key) async {
    final id = owner(session);
    validate(provider);
    if (key.trim().isEmpty || key.length > 4096) {
      throw AssistFailure(code: 'invalid');
    }
    final encrypted = await seal(master(session), id, provider, key.trim());
    final now = DateTime.now().toUtc();
    await StoredProviderKey.db.upsertRow(
      session,
      StoredProviderKey(
        owner: id,
        provider: provider,
        encryptedKey: encrypted,
        updatedAt: now,
        selectedAt: provider == 'serpapi' ? null : now,
      ),
      conflictColumns: (r) => [r.owner, r.provider],
    );
  }

  static Future<String?> read(Session session, String provider) async {
    final id = owner(session);
    validate(provider);
    final row = await StoredProviderKey.db.findFirstRow(
      session,
      where: (r) => r.owner.equals(id) & r.provider.equals(provider),
    );
    if (row == null) return null;
    try {
      return await open(master(session), id, provider, row.encryptedKey);
    } catch (_) {
      throw AssistFailure(code: 'vault_config');
    }
  }

  static Future<void> remove(Session session, String provider) async {
    final id = owner(session);
    validate(provider);
    await StoredProviderKey.db.deleteWhere(
      session,
      where: (r) => r.owner.equals(id) & r.provider.equals(provider),
    );
  }

  static Future<void> select(Session session, String provider) async {
    final id = owner(session);
    validate(provider);
    if (provider == 'serpapi') throw AssistFailure(code: 'invalid');
    final rows = await StoredProviderKey.db.updateWhere(
      session,
      where: (r) => r.owner.equals(id) & r.provider.equals(provider),
      columnValues: (r) => [r.selectedAt(DateTime.now().toUtc())],
    );
    if (rows.isEmpty) throw AssistFailure(code: 'invalid');
  }
}
