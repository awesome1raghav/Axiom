import 'package:axiom_client/axiom_client.dart' as api;
// ignore: deprecated_member_use
import 'package:flutter/widgets.dart';

import '../../app/tokens.dart';
import '../../core/scan/scan_lookup.dart';
import '../../shared/widgets/actions.dart';

/// The server's answer for the code in view, kept visibly apart from the
/// on-camera label, which is only ever the local reading.
class ScanResultCard extends StatelessWidget {
  const ScanResultCard({
    super.key,
    required this.entry,
    required this.onConfirm,
    required this.onRetry,
    required this.onContinue,
    this.continuing = false,
  });

  final LookupEntry entry;
  final VoidCallback onConfirm;
  final VoidCallback onRetry;
  final void Function(api.EquipmentRecord equipment) onContinue;
  final bool continuing;

  @override
  Widget build(BuildContext context) {
    final dark = AxiomTokens.dark;
    final c = dark.colors;
    final t = dark.text;
    final result = entry.resolution;

    final (heading, tone) = switch (entry.state) {
      LookupState.pending => (
        entry.attempts > 1
            ? 'LOCAL READING · RETRYING THE SERVER'
            : 'LOCAL READING · CHECKING THE SERVER',
        c.inkFaint,
      ),
      LookupState.offline => ('LOCAL READING · SERVER UNREACHABLE', c.caution),
      LookupState.signedOut => ('LOCAL READING ONLY', c.inkFaint),
      LookupState.refused => ('SERVER REFUSED THIS CODE', c.danger),
      LookupState.resolved =>
        entry.confirmed
            ? ('SERVER RESULT · CONFIRMED BY YOU', c.success)
            : ('SERVER RESULT · AWAITING YOUR REVIEW', c.accent),
    };

    Widget line(String text, {Color? color}) => Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(text, style: t.bodySmall.copyWith(color: color)),
    );

    final children = <Widget>[
      Text(heading, style: t.label.copyWith(color: tone)),
    ];

    switch (entry.state) {
      case LookupState.pending:
        children.add(
          line(
            'The label above is read on this device. The AXIOM registry has '
            'not answered yet.',
          ),
        );
      case LookupState.offline:
        children
          ..add(
            line(
              'The label above is still the local reading. This scan is kept '
              'and will be sent once, with the same request, when the server '
              'answers.',
            ),
          )
          ..add(
            Padding(
              padding: const EdgeInsets.only(top: AxiomSpace.sm),
              child: SecondaryAction(label: 'Retry now', onPressed: onRetry),
            ),
          );
      case LookupState.signedOut:
        children.add(
          line(
            'Sign in (Settings → Sign in to save sessions) to check codes '
            'against the AXIOM registry. Nothing was sent.',
          ),
        );
      case LookupState.refused:
        children.add(line(entry.message ?? 'The request was not accepted.'));
      case LookupState.resolved:
        if (result != null) children.addAll(_details(result, line, c));
    }

    if (entry.message != null && entry.state == LookupState.resolved) {
      children.add(line(entry.message!, color: c.danger));
    }

    if (result != null && entry.state == LookupState.resolved) {
      if (entry.canConfirm || entry.confirming) {
        children.add(
          Padding(
            padding: const EdgeInsets.only(top: AxiomSpace.sm),
            child: SecondaryAction(
              label: entry.confirming
                  ? 'Confirming'
                  : 'I checked this — confirm observation',
              expand: true,
              onPressed: entry.confirming ? null : onConfirm,
            ),
          ),
        );
      }
      final equipment = result.equipment;
      if (equipment != null && entry.confirmed) {
        children.add(
          Padding(
            padding: const EdgeInsets.only(top: AxiomSpace.sm),
            child: PrimaryAction(
              label: continuing ? 'Opening' : 'Continue to ${equipment.name}',
              expand: true,
              onPressed: continuing ? null : () => onContinue(equipment),
            ),
          ),
        );
      }
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AxiomSpace.md),
      decoration: BoxDecoration(
        color: c.surfaceRaised,
        borderRadius: AxiomRadius.card,
        border: Border.all(color: c.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: children,
      ),
    );
  }

  List<Widget> _details(
    api.ScanResolution r,
    Widget Function(String, {Color? color}) line,
    AxiomColors c,
  ) {
    final demo = (r.product?.isDemo ?? false) || (r.equipment?.isDemo ?? false);
    final status = switch (r.dateStatus) {
      'expired' => ' · passed',
      'today' => ' · today',
      _ => '',
    };
    final dateTone = switch (r.dateStatus) {
      'expired' || 'today' => c.danger,
      _ => null,
    };
    return [
      if (r.product != null) line(r.product!.name, color: c.ink),
      if (r.equipment != null) line(r.equipment!.name, color: c.ink),
      if (demo) line('Demonstration record, not a real product or unit.'),
      if (r.gtin != null) line('GTIN ${r.gtin}'),
      if (r.lotCode != null) line('Lot ${r.lotCode} (from the code)'),
      if (r.expiryDate != null)
        line('Expiry ${r.expiryDate}$status (from the code)', color: dateTone),
      if (r.bestBeforeDate != null && r.expiryDate == null)
        line(
          'Best before ${r.bestBeforeDate}$status (from the code)',
          color: dateTone,
        ),
      for (final issue in r.issues) line(issue, color: c.caution),
      for (final gap in r.unknown) line('Not known — $gap'),
      if (r.otherLots.isNotEmpty)
        line(
          '${r.lot == null ? 'Registered lots' : 'Other registered lots'}: '
          '${r.otherLots.map((l) => l.expiryDate == null ? l.lotCode : '${l.lotCode} (exp ${l.expiryDate})').join(', ')}',
        ),
      for (final e in r.evidence)
        line('${_field(e.field)}: ${e.value} — ${_source(e.source)}'),
      if (r.replayed) line('Already recorded; the stored result was returned.'),
    ];
  }

  static String _field(String field) => switch (field) {
    'gtin' => 'Product number',
    'lot' => 'Lot',
    'expiry' => 'Expiry',
    'best_before' => 'Best before',
    'product' => 'Product',
    'registered_lot' => 'Registered lot',
    'equipment' => 'Equipment',
    _ => field,
  };

  static String _source(String source) => switch (source) {
    'barcode' => 'read from the barcode',
    'demo_registry' => 'AXIOM demo registry',
    'registry' => 'AXIOM registry',
    _ => source,
  };
}
