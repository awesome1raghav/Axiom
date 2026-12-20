import 'dart:async';

import 'package:axiom_client/axiom_client.dart' as api;

import '../domain/domain.dart';
import '../ports/ports.dart';

/// Server lot lookups, behind a port so the tools can be tested.
abstract interface class LotsGateway {
  Future<api.LotExpiryAnswer> expiryOrder(String? gtin);
}

class ServerpodLotsGateway implements LotsGateway {
  ServerpodLotsGateway(this.client);
  final api.Client client;

  @override
  Future<api.LotExpiryAnswer> expiryOrder(String? gtin) async {
    try {
      return await client.lots
          .expiryOrder(gtin)
          .timeout(const Duration(seconds: 20));
    } on api.ServerpodClientUnauthorized {
      throw const AxiomFailure('Sign in so AXIOM can read your stored lots.');
    } catch (_) {
      throw const AxiomFailure('The AXIOM server could not be reached.');
    }
  }
}

/// The two things the session voice may do. Both answers are computed by
/// the app or server from stored records; the model only chooses the tool
/// and reads the result.
const sessionVoiceTools = <Map<String, Object?>>[
  {
    'name': 'which_lot_expires_first',
    'description':
        'Orders the stored lots of a product by date and says which comes '
        'first. Use for any question about which lot, batch or package '
        'expires, is used by, or is best before first. Without gtin it uses '
        'the product the user scanned most recently.',
    'parameters': {
      'type': 'OBJECT',
      'properties': {
        'gtin': {
          'type': 'STRING',
          'description': 'Product barcode number, only if the user said one.',
        },
      },
    },
  },
  {
    'name': 'show_part_connections',
    'description':
        'Selects a documented part of the reference in the 3D view, '
        'highlights the parts it is documented to connect to, and returns '
        'those connections and their sources. Without part it uses the part '
        'that is currently selected.',
    'parameters': {
      'type': 'OBJECT',
      'properties': {
        'part': {
          'type': 'STRING',
          'description': 'Part name or ID from the list of documented parts.',
        },
      },
    },
  },
];

String sessionVoiceInstruction(List<ComponentRef> parts) =>
    '''
You are AXIOM's voice inside an inspection session. The user holds a button
while speaking.

Documented parts of this reference: ${parts.isEmpty ? 'none' : parts.map((p) => '${p.name} (${p.id})').join('; ')}.

Rules:
- For any question about which lot, batch or package expires first, call
  which_lot_expires_first and read its "statement" word for word. Never
  compute, guess or round a date yourself. If it reports issues, mention them.
- For "what does this connect to", "show me the connector" and similar,
  call show_part_connections. A connector on this assembly is the part the
  user names; if they say "this", leave part empty. Say only the
  connections and sources it returns; if it returns none, say none are
  documented.
- If a tool returns an error, say so plainly.
- Never claim anything is safe, compatible or correctly assembled.
- Keep answers to one to three sentences.
''';

/// Runs the tools for one session.
class SessionVoiceTools {
  SessionVoiceTools({
    required this.lots,
    required this.parts,
    required this.sources,
    required this.selectedId,
    required this.onShowPart,
    required this.onLotAnswer,
  });

  final LotsGateway? lots;
  final List<ComponentRef> Function() parts;
  final List<SourceReference> Function() sources;
  final String? Function() selectedId;
  final void Function(ComponentRef part) onShowPart;
  final void Function(api.LotExpiryAnswer answer) onLotAnswer;

  Future<Map<String, Object?>> handle(
    String name,
    Map<String, dynamic> args,
  ) async {
    switch (name) {
      case 'which_lot_expires_first':
        final gateway = lots;
        if (gateway == null) {
          return {'error': 'Sign in so AXIOM can read your stored lots.'};
        }
        final gtin = args['gtin'];
        try {
          final answer = await gateway.expiryOrder(
            gtin is String && gtin.trim().isNotEmpty ? gtin : null,
          );
          onLotAnswer(answer);
          return {
            'statement': answer.statement,
            'issues': answer.issues,
            'lots': [
              for (final e in answer.entries)
                {
                  'lot': e.lotCode ?? 'unknown',
                  'date': e.date,
                  'kind': e.kind,
                  'source': e.source,
                },
            ],
          };
        } on AxiomFailure catch (f) {
          return {'error': f.message};
        }
      case 'show_part_connections':
        final query = args['part'];
        if (query != null && query is! String) {
          return {'error': 'Part must be a documented name or ID.'};
        }
        final part = resolvePart(query as String?);
        if (part == null) {
          return {
            'error': 'No documented part matches that.',
            'documentedParts': [for (final p in parts()) p.name],
          };
        }
        onShowPart(part);
        final all = parts();
        final linked = {
          ...part.relations
              .where((r) => r.kind == ComponentRelationKind.connectsTo)
              .map((r) => r.componentId),
          for (final c in all)
            if (c.relations.any(
              (r) =>
                  r.kind == ComponentRelationKind.connectsTo &&
                  r.componentId == part.id,
            ))
              c.id,
        };
        return {
          'part': part.name,
          'connectsTo': [
            for (final c in all)
              if (linked.contains(c.id)) c.name,
          ],
          'sources': [
            for (final s in sources())
              if (part.sourceIds.contains(s.id)) s.title,
          ],
          'shownIn3D': part.hasModelNode,
        };
      default:
        return {'error': 'Unknown tool $name.'};
    }
  }

  /// By ID, exact name, or a name containing the words; falls back to the
  /// selected part only when nothing was named.
  ComponentRef? resolvePart(String? query) {
    final all = parts();
    final q = query?.trim().toLowerCase() ?? '';
    if (q.isEmpty || q == 'this' || q == 'this connector') {
      final id = selectedId();
      return all.where((p) => p.id == id).firstOrNull;
    }
    return all.where((p) => p.id.toLowerCase() == q).firstOrNull ??
        all.where((p) => p.name.toLowerCase() == q).firstOrNull ??
        all.where((p) => p.name.toLowerCase().contains(q)).firstOrNull ??
        all.where((p) => q.contains(p.name.toLowerCase())).firstOrNull;
  }
}
