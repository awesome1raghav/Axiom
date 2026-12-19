import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:axiom_client/axiom_client.dart' show VisualMatch;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import 'visual_reference.dart';
import '../../app/routes.dart';
import '../../app/tokens.dart';
import '../../core/answers/answer_service.dart';
import '../../core/ports/ports.dart';
import '../../core/providers.dart';
import '../../shared/failure_text.dart';
import '../../shared/widgets/actions.dart';
import '../../shared/widgets/fields.dart';
import '../../shared/widgets/states.dart';

class VisualSearchPanel extends ConsumerStatefulWidget {
  const VisualSearchPanel({
    super.key,
    required this.photo,
    this.onSelected,
    this.selectedUrl,
  });

  final Uint8List photo;
  final ValueChanged<VisualMatch?>? onSelected;
  final String? selectedUrl;

  @override
  ConsumerState<VisualSearchPanel> createState() => _VisualSearchPanelState();
}

class _VisualSearchPanelState extends ConsumerState<VisualSearchPanel> {
  bool _searching = false;
  List<VisualMatch>? _matches;
  String? _error;

  Future<void> _search() async {
    if (_searching) return;
    final key = ref
        .read(answerServiceProvider)
        .credentialFor(AnswerProvider.serpApi);
    final gateway = ref.read(assistGatewayProvider);
    if (key == null || gateway == null) return;
    widget.onSelected?.call(null);
    setState(() {
      _searching = true;
      _error = null;
      _matches = null;
    });
    try {
      final image = await _preparePhoto(widget.photo);
      if (!mounted) return;
      final matches = await gateway.searchPhoto(key, image);
      if (mounted) {
        setState(
          () => _matches = matches
              .where((match) => suggestVisualReference([match]) != null)
              .toList(),
        );
        widget.onSelected?.call(suggestVisualReference(matches));
      }
    } catch (error) {
      if (mounted) setState(() => _error = messageFor(error));
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  Future<ByteData> _preparePhoto(Uint8List photo) async {
    for (final width in [480, 360, 256]) {
      final codec = await ui.instantiateImageCodec(
        photo,
        targetWidth: width,
        allowUpscaling: false,
      );
      try {
        final frame = await codec.getNextFrame();
        try {
          final bytes = await frame.image.toByteData(
            format: ui.ImageByteFormat.png,
          );
          if (bytes != null && bytes.lengthInBytes <= 300 * 1024) return bytes;
        } finally {
          frame.image.dispose();
        }
      } finally {
        codec.dispose();
      }
    }
    throw const AxiomFailure('This photo is too large for visual search.');
  }

  Future<void> _open(VisualMatch match) async {
    try {
      if (await launchUrl(Uri.parse(match.url), webOnlyWindowName: '_blank')) {
        return;
      }
    } on Exception {
      // Browser policies may prevent a new tab from opening.
    }
    if (mounted) setState(() => _error = 'Could not open the source page.');
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ax.text;
    final configured =
        ref
            .watch(answerServiceProvider)
            .credentialFor(AnswerProvider.serpApi) !=
        null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader(title: 'Visual search'),
        Text(
          'Send this photo to SerpApi for a Google Lens search. Compare similar images '
          'and source pages. AXIOM will suggest a reference and wait for your approval.',
          style: t.bodyMuted,
        ),
        const SizedBox(height: AxiomSpace.sm),
        SecondaryAction(
          label: _searching
              ? 'Looking for similar images'
              : configured
              ? 'Send photo to Google Lens'
              : 'Connect Google Lens in Settings',
          expand: true,
          onPressed: _searching
              ? null
              : configured
              ? _search
              : () => Navigator.of(context).pushNamed(AxiomRoutes.settings),
        ),
        if (_error case final message?) ...[
          const SizedBox(height: AxiomSpace.sm),
          StatusBanner(message: message, tone: BannerTone.caution),
        ],
        if (_matches case final matches?) ...[
          const SizedBox(height: AxiomSpace.md),
          Text(
            matches.isEmpty
                ? 'No similar images found.'
                : 'Possible matches · unverified',
            style: t.label,
          ),
          for (final match in matches) ...[
            const SizedBox(height: AxiomSpace.sm),
            Text(match.title, style: t.body),
            if (widget.onSelected != null)
              SecondaryAction(
                label: widget.selectedUrl == match.url
                    ? 'Selected suggestion · awaiting approval'
                    : 'Use this reference instead',
                onPressed: widget.selectedUrl == match.url
                    ? null
                    : () => widget.onSelected?.call(match),
              ),
            TextAction(
              label: 'Open ${match.source}',
              onPressed: () => _open(match),
            ),
          ],
        ],
      ],
    );
  }
}
