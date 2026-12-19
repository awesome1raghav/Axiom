import 'dart:convert';
import 'package:axiom_server/src/provider_key_vault.dart';
import 'package:test/test.dart';

void main() {
  final master = base64Encode(List<int>.generate(32, (i) => i));
  test(
    'established cipher round-trip protects stored plaintext and binds account/provider',
    () async {
      final encoded = await ProviderKeyVault.seal(
        master,
        'owner',
        'gemini',
        'fixture-provider-key',
      );
      expect(encoded, isNot(contains('fixture-provider-key')));
      expect(
        await ProviderKeyVault.open(master, 'owner', 'gemini', encoded),
        'fixture-provider-key',
      );
      await expectLater(
        ProviderKeyVault.open(master, 'other', 'gemini', encoded),
        throwsException,
      );
      await expectLater(
        ProviderKeyVault.open(master, 'owner', 'groq', encoded),
        throwsException,
      );
    },
  );
}
