import 'package:axiom_server/src/provider_key_vault.dart';
import 'package:axiom_server/src/generated/protocol.dart';
import 'package:axiom_server/src/endpoints/provider_connection_endpoint.dart';
import 'package:test/test.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Private provider connections', (sessions, endpoints) {
    test(
      'anonymous callers cannot list, save, delete or select credentials',
      () async {
        expect(ProviderConnectionEndpoint().logSessions, isFalse);
        await expectLater(
          endpoints.providerConnection.status(sessions),
          throwsException,
        );
        await expectLater(
          endpoints.providerConnection.save(sessions, 'gemini', 'fixture-key'),
          throwsException,
        );
        await expectLater(
          endpoints.providerConnection.remove(sessions, 'gemini'),
          throwsException,
        );
        await expectLater(
          endpoints.providerConnection.select(sessions, 'gemini'),
          throwsException,
        );
      },
    );
    test(
      'account keys persist encrypted, restore metadata only, and remain isolated',
      () async {
        TestSessionBuilder account(String id) => sessions.copyWith(
          authentication: AuthenticationOverride.authenticationInfo(id, {}),
        );
        final owner = account('vault-owner');
        final other = account('vault-other');
        final local = owner.build();
        addTearDown(local.close);
        await ProviderKeyVault.save(local, 'gemini', 'fixture-gemini');
        await ProviderKeyVault.save(local, 'groq', 'fixture-groq');
        await ProviderKeyVault.save(local, 'serpapi', 'fixture-search');
        await expectLater(
          endpoints.providerConnection.save(owner, 'gemini', ''),
          throwsA(isA<AssistFailure>()),
        );
        expect(await ProviderKeyVault.read(local, 'gemini'), 'fixture-gemini');
        final restored = await endpoints.providerConnection.status(
          account('vault-owner'),
        );
        expect(restored.providers.toSet(), {'gemini', 'groq', 'serpapi'});
        expect(restored.textProvider, 'groq');
        expect(restored.vaultReady, isTrue);
        expect(restored.toJson().toString(), isNot(contains('fixture-')));
        final records = await StoredProviderKey.db.find(local);
        expect(
          records.every((r) => !r.encryptedKey.contains('fixture-')),
          isTrue,
        );
        expect(await ProviderKeyVault.read(local, 'gemini'), 'fixture-gemini');
        expect(
          (await endpoints.providerConnection.status(other)).providers,
          isEmpty,
        );
        await endpoints.providerConnection.remove(other, 'gemini');
        expect(await ProviderKeyVault.read(local, 'gemini'), 'fixture-gemini');
        await endpoints.providerConnection.select(owner, 'gemini');
        expect(
          (await endpoints.providerConnection.status(owner)).textProvider,
          'gemini',
        );
        await endpoints.providerConnection.remove(owner, 'gemini');
        expect(
          (await endpoints.providerConnection.status(owner)).providers,
          isNot(contains('gemini')),
        );
        await ProviderKeyVault.save(local, 'groq', 'fixture-groq-replacement');
        expect(
          await ProviderKeyVault.read(local, 'groq'),
          'fixture-groq-replacement',
        );
        expect((await StoredProviderKey.db.find(local)).length, 2);
      },
    );
  });
}
