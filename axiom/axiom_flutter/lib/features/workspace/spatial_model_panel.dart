import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/widgets.dart';

import '../../app/tokens.dart';
import '../../core/domain/domain.dart';
import '../../core/spatial/model_viewer_host.dart';
import '../../core/spatial/spatial_model_controller.dart';
import '../../shared/widgets/actions.dart';
import '../../shared/widgets/fields.dart';
import '../../shared/widgets/states.dart';

/// The reference model, detached from the camera: orbit, explode, tap a
/// part. Tapped parts open their documented record; the parts they connect
/// to are highlighted from the catalogue's relations.
class SpatialModelPanel extends StatefulWidget {
  const SpatialModelPanel({
    super.key,
    required this.modelAsset,
    required this.components,
    required this.selectedId,
    required this.revisionStatus,
    required this.onTapPart,
    this.hostFactory = createModelViewerHost,
  });

  final String modelAsset;
  final List<ComponentRef> components;
  final String? selectedId;
  final RevisionStatus revisionStatus;
  final ValueChanged<ComponentRef> onTapPart;
  final ModelViewerHost Function() hostFactory;

  @override
  State<SpatialModelPanel> createState() => _SpatialModelPanelState();
}

class _SpatialModelPanelState extends State<SpatialModelPanel> {
  late SpatialModelController _model = _create();

  SpatialModelController _create() => SpatialModelController(
    host: widget.hostFactory(),
    modelAsset: widget.modelAsset,
    components: widget.components,
    loadAsset: rootBundle.load,
    onTap: (part) {
      if (part != null) widget.onTapPart(part);
    },
  )..addListener(_changed);

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    _model.select(widget.selectedId);
  }

  @override
  void didUpdateWidget(SpatialModelPanel old) {
    super.didUpdateWidget(old);
    if (old.selectedId != widget.selectedId) _model.select(widget.selectedId);
  }

  void _retry() {
    final selected = widget.selectedId;
    setState(() {
      _model.dispose();
      _model = _create()..select(selected);
    });
  }

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;
    final t = context.ax.text;
    final m = _model;
    final selected = widget.components
        .where((x) => x.id == widget.selectedId)
        .firstOrNull;
    final links = selected == null ? const [] : m.connectionsOf(selected.id);

    if (m.phase == ModelPhase.unsupported) {
      return StatusBanner(
        title: '3D view not available here',
        message: m.message ?? '',
        tone: BannerTone.neutral,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.revisionStatus != RevisionStatus.confirmed) ...[
          StatusBanner(
            tone: BannerTone.caution,
            message:
                'Revision A model, shown for orientation. Your unit\'s '
                'revision is not confirmed, so it may differ from this '
                'model.',
          ),
          const SizedBox(height: AxiomSpace.md),
        ],
        ClipRRect(
          borderRadius: AxiomRadius.card,
          child: SizedBox(
            height: 320,
            child: Stack(
              fit: StackFit.expand,
              children: [
                m.host.view(),
                if (m.phase != ModelPhase.ready)
                  ColoredBox(
                    color: c.surfaceSunken,
                    child: Center(
                      child: m.phase == ModelPhase.failed
                          ? Padding(
                              padding: const EdgeInsets.all(AxiomSpace.lg),
                              child: InlineError(
                                title: 'The 3D model did not load',
                                message: m.message ?? '',
                                onRetry: _retry,
                              ),
                            )
                          : LoadingState(
                              label: m.phase == ModelPhase.starting
                                  ? 'Starting the 3D viewer'
                                  : 'Loading the model',
                              compact: true,
                            ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AxiomSpace.sm),
        Row(
          children: [
            Expanded(
              child: SecondaryAction(
                label: m.exploded ? 'Assemble' : 'Explode parts',
                onPressed: m.phase == ModelPhase.ready
                    ? () => m.setExploded(!m.exploded)
                    : null,
              ),
            ),
            const SizedBox(width: AxiomSpace.sm),
            TextAction(
              label: 'Reset view',
              onPressed: m.phase == ModelPhase.ready ? m.resetView : null,
            ),
          ],
        ),
        const SizedBox(height: AxiomSpace.sm),
        Text(
          selected == null
              ? 'Tap a part to see what it connects to and where that is '
                    'documented. Drag to orbit, pinch or scroll to zoom.'
              : links.isEmpty
              ? '${selected.name}: no documented connections.'
              : '${selected.name} (blue) connects to '
                    '${links.map((x) => x.name).join(', ')} (amber), per the '
                    'reference documentation.',
          style: t.bodySmall.copyWith(color: c.inkMuted),
        ),
        if (m.phase == ModelPhase.ready && m.missing.isNotEmpty) ...[
          const SizedBox(height: AxiomSpace.xs),
          Text(
            'Not in the model: ${m.missing.map((x) => x.name).join(', ')}. '
            'Those parts are documented below only.',
            style: t.bodySmall.copyWith(color: c.caution),
          ),
        ],
        if (m.phase == ModelPhase.ready) ...[
          const SizedBox(height: AxiomSpace.xs),
          SectionHeader(
            title: 'Model',
            caption:
                'Simplified sample model ${m.modelVersion ?? ''} authored for '
                'AXIOM from the TA-1 description. Not CAD; not for '
                'measurements.',
          ),
        ],
      ],
    );
  }
}
