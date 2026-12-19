import 'dart:convert';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../inspection_catalog_data.dart';

class ReferenceCatalogEndpoint extends Endpoint {
  Future<InspectionCatalog> read(Session session) async => InspectionCatalog(
    references: InspectionCatalogData.references,
    components: InspectionCatalogData.components,
    sources: InspectionCatalogData.sources,
    guides: InspectionCatalogData.guides,
  );
}

class InspectionEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  static const _limit = 50;
  static const _maxContentBytes = 48 * 1024;

  Future<List<InspectionEntry>> list(Session session) async {
    final owner = session.authenticated!.userIdentifier;
    final records = await StoredInspection.db.find(
      session,
      where: (row) => row.owner.equals(owner),
      orderByList: (row) => [row.updatedAt.desc(), row.sessionKey.asc()],
      limit: _limit,
    );
    return records.map(_toEntry).toList();
  }

  Future<InspectionEntry> read(Session session, String sessionKey) async =>
      _toEntry(await _owned(session, sessionKey));

  Future<InspectionEntry> create(
    Session session,
    InspectionContent content,
  ) async {
    final owner = session.authenticated!.userIdentifier;
    final count = await StoredInspection.db.count(
      session,
      where: (row) => row.owner.equals(owner),
    );
    if (count >= _limit) throw InspectionFailure(code: 'limit');

    final now = DateTime.now().toUtc();
    final result = await StoredInspection.db.insertRow(
      session,
      StoredInspection(
        owner: owner,
        sessionKey: const Uuid().v4().toString(),
        version: 1,
        createdAt: now,
        updatedAt: now,
        contentJson: _encode(content),
      ),
    );
    return _toEntry(result);
  }

  Future<InspectionEntry> save(
    Session session,
    String sessionKey,
    int expectedVersion,
    InspectionContent content,
  ) async {
    final record = await _owned(session, sessionKey);
    final updated = await StoredInspection.db.updateWhere(
      session,
      where: (row) =>
          row.id.equals(record.id!) &
          row.owner.equals(record.owner) &
          row.version.equals(expectedVersion),
      columnValues: (row) => [
        row.contentJson(_encode(content)),
        row.version(expectedVersion + 1),
        row.updatedAt(DateTime.now().toUtc()),
      ],
    );
    if (updated.isEmpty) throw InspectionFailure(code: 'conflict');
    return _toEntry(updated.single);
  }

  Future<void> delete(Session session, String sessionKey) async {
    final owner = session.authenticated!.userIdentifier;
    // With the owner in the predicate, a repeated delete is harmless.
    await StoredInspection.db.deleteWhere(
      session,
      where: (row) =>
          row.owner.equals(owner) & row.sessionKey.equals(sessionKey),
    );
  }

  Future<InspectionAnswer?> referenceAnswer(
    Session session,
    String sessionKey,
    String question,
    String? componentId,
  ) async {
    final stored = _toEntry(await _owned(session, sessionKey)).content;
    final referenceId = stored.referenceId;
    if (referenceId == null || question.length > 2000) return null;

    final normalized = question.toLowerCase().trim();
    // This answers simple part descriptions only. Everything else needs a
    // connected answer service or a person qualified to interpret the evidence.
    if (!RegExp(r'^(what (is|does) |describe )').hasMatch(normalized)) {
      return null;
    }
    for (final part in InspectionCatalogData.components) {
      if (part.referenceId != referenceId || part.description == null) continue;
      final name = part.name.toLowerCase();
      final explicitlyNamed = {
        'what is the $name?',
        'what does the $name do?',
        'describe the $name',
      }.contains(normalized);
      final pointsAtSelection =
          componentId == part.id &&
          {
            'what is this part?',
            'what does this part do?',
            'describe this part',
          }.contains(normalized);
      if (!explicitlyNamed && !pointsAtSelection) continue;
      return InspectionAnswer(
        text: part.description!,
        componentId: part.id,
        sourceIds: part.sourceIds ?? [],
        isSample: true,
      );
    }
    return null;
  }

  Future<StoredInspection> _owned(Session session, String sessionKey) async {
    final owner = session.authenticated!.userIdentifier;
    final record = await StoredInspection.db.findFirstRow(
      session,
      where: (row) =>
          row.owner.equals(owner) & row.sessionKey.equals(sessionKey),
    );
    if (record == null) throw InspectionFailure(code: 'missing');
    return record;
  }

  static String _encode(InspectionContent content) {
    final title = content.title.trim();
    if (title.isEmpty ||
        title.length > 160 ||
        content.conversation.any((turn) => turn.text.length > 2000) ||
        content.evidence.any((item) => item.summary.length > 2000) ||
        content.captures.any(
          (capture) =>
              capture.sampleAsset != null &&
              (capture.origin != 'sample' ||
                  !RegExp(
                    r'^assets/[a-zA-Z0-9_-]+(?:/[a-zA-Z0-9_.-]+)+$',
                  ).hasMatch(capture.sampleAsset!) ||
                  capture.sampleAsset!.split('/').contains('..')),
        )) {
      throw InspectionFailure(code: 'invalid');
    }
    final json = jsonEncode(content.toJson());
    if (utf8.encode(json).length > _maxContentBytes) {
      throw InspectionFailure(code: 'tooLarge');
    }
    return json;
  }

  static InspectionEntry _toEntry(StoredInspection record) => InspectionEntry(
    sessionKey: record.sessionKey,
    createdAt: record.createdAt,
    updatedAt: record.updatedAt,
    version: record.version,
    content: InspectionContent.fromJson(
      jsonDecode(record.contentJson) as Map<String, dynamic>,
    ),
  );
}
