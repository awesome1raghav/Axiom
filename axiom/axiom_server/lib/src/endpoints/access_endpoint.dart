import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

class AccessEndpoint extends Endpoint {
  Future<bool> status(Session session) async {
    await AccessRequest.db.findFirstRow(session, orderBy: (row) => row.id);
    return true;
  }

  Future<bool> request(Session session, String email) async {
    final normalized = email.trim().toLowerCase();
    if (normalized.length > 254 ||
        !RegExp(r'^[^\s@<>]+@[^\s@<>]+\.[^\s@<>]{2,}$').hasMatch(normalized)) {
      return false;
    }
    final exists = await AccessRequest.db.findFirstRow(
      session,
      where: (row) => row.email.equals(normalized),
    );
    if (exists != null) return true;

    try {
      await AccessRequest.db.insertRow(
        session,
        AccessRequest(email: normalized, createdAt: DateTime.now().toUtc()),
      );
    } on DatabaseUniqueViolationException {
      // Prior submissions receive the same receipt to avoid revealing membership.
    }
    return true;
  }
}
