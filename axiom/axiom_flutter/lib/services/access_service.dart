import 'package:axiom_client/axiom_client.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../client.dart';

final serverpodClientProvider = Provider((ref) => client);

final accessServiceProvider = Provider(
  (ref) => AccessService(ref.watch(serverpodClientProvider).access),
);

class AccessService {
  const AccessService(this.endpoint);
  final EndpointAccess endpoint;

  Future<bool> status() async {
    try {
      return await endpoint.status().timeout(const Duration(seconds: 8));
    } catch (_) {
      return false;
    }
  }

  Future<void> request(String email) async {
    try {
      final accepted = await endpoint
          .request(email)
          .timeout(const Duration(seconds: 12));
      if (!accepted) {
        throw const AccessException('Enter a complete email address.');
      }
    } on AccessException {
      rethrow;
    } catch (_) {
      throw const AccessException(
        'The request could not be saved. Please retry.',
      );
    }
  }
}

class AccessException implements Exception {
  const AccessException(this.message);
  final String message;
}

bool isValidEmail(String value) =>
    value.length <= 254 &&
    RegExp(r'^[^\s@<>]+@[^\s@<>]+\.[^\s@<>]{2,}$').hasMatch(value);
