import 'package:http/http.dart' as http;
import 'package:serverpod/serverpod.dart';
import '../generated/protocol.dart';
import '../provider_key_vault.dart';
import '../provider_requests.dart';

class ProviderConnectionEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;
  @override
  bool get logSessions => false;
  Future<ProviderConnections> status(Session session) =>
      ProviderKeyVault.status(session);
  Future<ProviderConnections> save(
    Session session,
    String provider,
    String key,
  ) async {
    ProviderKeyVault.owner(session);
    ProviderKeyVault.validate(provider);
    ProviderKeyVault.master(session);
    if (key.trim().isEmpty || key.length > 4096) {
      throw AssistFailure(code: 'invalid');
    }
    final client = http.Client();
    try {
      await ProviderRequests(client).check(provider, key.trim());
    } finally {
      client.close();
    }
    await ProviderKeyVault.save(session, provider, key);
    return ProviderKeyVault.status(session);
  }

  Future<ProviderConnections> remove(Session session, String provider) async {
    await ProviderKeyVault.remove(session, provider);
    return ProviderKeyVault.status(session);
  }

  Future<ProviderConnections> select(Session session, String provider) async {
    await ProviderKeyVault.select(session, provider);
    return ProviderKeyVault.status(session);
  }
}
