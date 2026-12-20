import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// Membership rules shared by every workspace-scoped endpoint.
class WorkspaceAccess {
  static String user(Session session) => session.authenticated!.userIdentifier;

  /// The caller's membership, or `not_found`. A non-member cannot tell a
  /// workspace that exists from one that does not.
  static Future<WorkspaceMember> member(
    Session session,
    int workspaceId,
  ) async {
    final found = await memberOrNull(session, workspaceId, user(session));
    if (found == null) {
      throw WorkspaceFailure(code: 'not_found', message: 'No such workspace.');
    }
    return found;
  }

  static Future<WorkspaceMember?> memberOrNull(
    Session session,
    int workspaceId,
    String userId,
  ) => WorkspaceMember.db.findFirstRow(
    session,
    where: (row) =>
        row.workspaceId.equals(workspaceId) & row.userId.equals(userId),
  );

  static String channel(int workspaceId) => 'axiom-workspace-$workspaceId';

  static Future<WorkspaceSummary> summary(
    Session session,
    Workspace workspace,
    WorkspaceMember member,
  ) async => WorkspaceSummary(
    id: workspace.id!,
    name: workspace.name,
    role: member.role,
    isOwner: member.role == 'owner',
    memberCount: await WorkspaceMember.db.count(
      session,
      where: (row) => row.workspaceId.equals(workspace.id),
    ),
  );
}

/// Creating a workspace, inviting a second account by a code the owner
/// hands over in person, and joining. Nothing is ever sent automatically.
class WorkspacesEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  static const _maxOwned = 20;
  static const _inviteLife = Duration(hours: 48);
  static const _alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

  Future<WorkspaceSummary> create(Session session, String name) async {
    final owner = WorkspaceAccess.user(session);
    final trimmed = name.trim();
    if (trimmed.isEmpty || trimmed.length > 80) {
      throw WorkspaceFailure(code: 'invalid', message: 'Name 1–80 characters.');
    }
    final owned = await Workspace.db.count(
      session,
      where: (row) => row.ownerId.equals(owner),
    );
    if (owned >= _maxOwned) {
      throw WorkspaceFailure(code: 'limit', message: 'Too many workspaces.');
    }
    return session.db.transaction((tx) async {
      final now = DateTime.now().toUtc();
      final workspace = await Workspace.db.insertRow(
        session,
        Workspace(name: trimmed, ownerId: owner, createdAt: now),
        transaction: tx,
      );
      final member = await WorkspaceMember.db.insertRow(
        session,
        WorkspaceMember(
          workspaceId: workspace.id!,
          userId: owner,
          role: 'owner',
          joinedAt: now,
        ),
        transaction: tx,
      );
      return WorkspaceSummary(
        id: workspace.id!,
        name: workspace.name,
        role: member.role,
        isOwner: true,
        memberCount: 1,
      );
    });
  }

  Future<List<WorkspaceSummary>> mine(Session session) async {
    final memberships = await WorkspaceMember.db.find(
      session,
      where: (row) => row.userId.equals(WorkspaceAccess.user(session)),
      orderBy: (row) => row.joinedAt,
    );
    final result = <WorkspaceSummary>[];
    for (final member in memberships) {
      final workspace = await Workspace.db.findById(
        session,
        member.workspaceId,
      );
      if (workspace != null) {
        result.add(await WorkspaceAccess.summary(session, workspace, member));
      }
    }
    return result;
  }

  /// A single-use code, valid for 48 hours. Owner only. The code is shown
  /// once; only its hash is stored.
  Future<WorkspaceInviteCode> createInvite(
    Session session,
    int workspaceId,
  ) async {
    final member = await WorkspaceAccess.member(session, workspaceId);
    if (member.role != 'owner') {
      throw WorkspaceFailure(
        code: 'forbidden',
        message: 'Only the owner can invite.',
      );
    }
    final random = Random.secure();
    final code = List.generate(
      10,
      (_) => _alphabet[random.nextInt(_alphabet.length)],
    ).join();
    final expiresAt = DateTime.now().toUtc().add(_inviteLife);
    await WorkspaceInvite.db.insertRow(
      session,
      WorkspaceInvite(
        workspaceId: workspaceId,
        codeHash: await _hash(code),
        createdBy: member.userId,
        expiresAt: expiresAt,
      ),
    );
    return WorkspaceInviteCode(code: code, expiresAt: expiresAt);
  }

  Future<WorkspaceSummary> join(Session session, String code) async {
    final userId = WorkspaceAccess.user(session);
    final normalised = code.trim().toUpperCase().replaceAll(' ', '');
    if (normalised.length != 10) {
      throw WorkspaceFailure(code: 'invalid', message: 'Invalid code.');
    }
    final hash = await _hash(normalised);
    return session.db.transaction((tx) async {
      final invite = await WorkspaceInvite.db.findFirstRow(
        session,
        where: (row) => row.codeHash.equals(hash),
        transaction: tx,
        lockMode: LockMode.forUpdate,
      );
      final now = DateTime.now().toUtc();
      if (invite == null ||
          invite.usedBy != null ||
          invite.expiresAt.isBefore(now)) {
        throw WorkspaceFailure(
          code: 'invalid',
          message: 'This code is unknown, used or expired.',
        );
      }
      final workspace = await Workspace.db.findById(
        session,
        invite.workspaceId,
        transaction: tx,
      );
      if (workspace == null) {
        throw WorkspaceFailure(code: 'invalid', message: 'Invalid code.');
      }
      var member = await WorkspaceAccess.memberOrNull(
        session,
        workspace.id!,
        userId,
      );
      if (member == null) {
        member = await WorkspaceMember.db.insertRow(
          session,
          WorkspaceMember(
            workspaceId: workspace.id!,
            userId: userId,
            role: 'member',
            joinedAt: now,
          ),
          transaction: tx,
        );
        invite
          ..usedBy = userId
          ..usedAt = now;
        await WorkspaceInvite.db.updateRow(session, invite, transaction: tx);
      }
      return WorkspaceAccess.summary(session, workspace, member);
    });
  }

  /// Owner removes a member, or a member leaves. Open streams of the
  /// removed account end with a `revoked` event.
  Future<void> removeMember(
    Session session,
    int workspaceId,
    String userId,
  ) async {
    final caller = await WorkspaceAccess.member(session, workspaceId);
    final self = caller.userId == userId;
    if (!self && caller.role != 'owner') {
      throw WorkspaceFailure(code: 'forbidden', message: 'Owner only.');
    }
    final target = await WorkspaceAccess.memberOrNull(
      session,
      workspaceId,
      userId,
    );
    if (target == null) return;
    if (target.role == 'owner') {
      throw WorkspaceFailure(
        code: 'forbidden',
        message: 'The owner cannot be removed.',
      );
    }
    await WorkspaceMember.db.deleteRow(session, target);
    await session.messages.postMessage(
      WorkspaceAccess.channel(workspaceId),
      WorkspaceEvent(workspaceId: workspaceId, kind: 'membership'),
    );
  }

  static Future<String> _hash(String code) async {
    final digest = await Sha256().hash(utf8.encode('axiom-invite:$code'));
    return base64Url.encode(digest.bytes);
  }
}
