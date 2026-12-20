import 'dart:async';
import 'dart:typed_data';

import 'package:axiom_client/axiom_client.dart' as api;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../app/tokens.dart';
import '../../core/domain/domain.dart';
import '../../core/providers.dart';
import '../../core/spatial/model_viewer_host.dart';
import '../../core/spatial/spatial_model_controller.dart';
import '../../core/workspace/workspace_gateway.dart' show newPackageId;
import '../../shared/widgets/actions.dart';
import '../../shared/widgets/states.dart';

/// A local approximation for an object without a catalogue model. Account
/// changes destroy this state, including image pixels and downloaded geometry.
class GeneratedModelPanel extends ConsumerWidget {
  const GeneratedModelPanel({super.key, required this.session});
  final InspectionSession session;
  @override
  Widget build(BuildContext context, WidgetRef ref) => _GenerationPanel(
    key: ValueKey('${ref.watch(inspectionAccountProvider)}:${session.id}'),
    session: session,
  );
}

class _GenerationPanel extends ConsumerStatefulWidget {
  const _GenerationPanel({super.key, required this.session});
  final InspectionSession session;
  @override
  ConsumerState<_GenerationPanel> createState() => _GenerationPanelState();
}

class _GenerationPanelState extends ConsumerState<_GenerationPanel> {
  api.ReconstructionJob? _job;
  ByteData? _model;
  Uint8List? _photo;
  String? _requestId;
  String? _message;
  bool _busy = false;
  bool _polling = false;
  Timer? _timer;

  api.Client? get _client {
    if (ref.read(inspectionAccountProvider) == null) return null;
    final client = ref.read(inspectionClientProvider);
    if (client == null) return null;
    // Never upload a local reconstruction photo to a deployed backend.
    final host = Uri.tryParse(client.host)?.host;
    return host == 'localhost' || host == '127.0.0.1' ? client : null;
  }

  @override
  void initState() {
    super.initState();
    unawaited(_restore());
  }

  Future<void> _restore() async {
    final client = _client;
    if (client == null) return;
    try {
      final job = await client.reconstruction
          .latest(widget.session.id)
          .timeout(const Duration(seconds: 15));
      if (!mounted) return;
      setState(() => _job = job);
      if (job != null) await _poll();
    } catch (_) {
      if (mounted) {
        setState(
          () => _message =
              'Could not restore the local preview. Check the server connection.',
        );
      }
    }
  }

  Future<void> _choose() async {
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        imageQuality: 90,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      if (bytes.length > 7 * 1024 * 1024) {
        setState(() => _message = 'Choose a photo below 7 MB.');
        return;
      }
      setState(() {
        _photo = bytes;
        _requestId = null;
        _message = null;
        _model = null;
        _job = null;
      });
    } catch (_) {
      if (mounted) setState(() => _message = 'The photo could not be opened.');
    }
  }

  Future<void> _generate() async {
    final client = _client;
    if (_busy || client == null) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      final image =
          _photo ??
          (await latestPhoto(
            widget.session,
            ref.read(photoCacheProvider),
          ))?.bytes;
      if (!mounted) return;
      if (image == null) {
        setState(
          () => _message = 'Choose a photo or capture a new view first.',
        );
        return;
      }
      _requestId ??= newPackageId();
      final job = await client.reconstruction
          .start(widget.session.id, _requestId!, ByteData.sublistView(image))
          .timeout(const Duration(seconds: 30));
      if (!mounted) return;
      setState(() {
        _job = job;
        _model = null;
        _photo = image;
      });
      await _poll();
    } on api.ReconstructionFailure catch (error) {
      if (mounted) setState(() => _message = error.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => _message =
              'The local server did not answer. Retry keeps the same request.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _poll() async {
    final id = _job?.id;
    final client = _client;
    if (id == null || client == null || _polling || !mounted) return;
    _polling = true;
    try {
      final job = await client.reconstruction
          .status(id)
          .timeout(const Duration(seconds: 25));
      if (!mounted) return;
      setState(() => _job = job);
      if (job.status == 'ready') {
        _timer?.cancel();
        _timer = null;
        final bytes = await client.reconstruction
            .model(id)
            .timeout(const Duration(seconds: 25));
        if (mounted) {
          setState(() {
            _model = bytes;
            _requestId = null;
            _message = null;
          });
        }
      } else if (job.status == 'failed') {
        _timer?.cancel();
        _timer = null;
        _requestId = null;
      } else {
        _timer ??= Timer.periodic(
          const Duration(seconds: 2),
          (_) => unawaited(_poll()),
        );
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _message =
              'Preview status unavailable. Tap Check progress to retry.',
        );
      }
      _timer?.cancel();
      _timer = null;
    } finally {
      _polling = false;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final running = _job?.status == 'queued' || _job?.status == 'running';
    final enabled = _client != null;
    return ListView(
      padding: const EdgeInsets.all(AxiomSpace.lg),
      children: [
        const StatusBanner(
          title: 'AI-generated approximation',
          message:
              'An orientation view of the outside shape. Hidden surfaces are estimated. No documented parts, measurements or assembly instructions.',
        ),
        const SizedBox(height: AxiomSpace.md),
        if (!enabled)
          const Text(
            'Local generation requires a signed-in account on this PC’s local AXIOM server. Photos are not sent to the Cloud app.',
          ),
        if (_photo != null)
          Padding(
            padding: const EdgeInsets.only(bottom: AxiomSpace.md),
            child: Image.memory(_photo!, height: 120, fit: BoxFit.contain),
          ),
        if (_model != null)
          _GeneratedViewer(key: ValueKey(_job!.id), bytes: _model!),
        if (_job != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AxiomSpace.md),
            child: Text(_job!.message),
          ),
        if (_message != null)
          Padding(
            padding: const EdgeInsets.only(bottom: AxiomSpace.md),
            child: Text(_message!),
          ),
        if (_message != null && _job != null && !running)
          TextAction(label: 'Check saved preview', onPressed: _poll),
        if (running) ...[
          const LoadingState(
            label: 'Building the local 3D preview',
            compact: true,
          ),
          TextAction(label: 'Check progress', onPressed: _poll),
        ] else ...[
          SecondaryAction(
            label: 'Choose photo',
            onPressed: enabled && !_busy ? _choose : null,
          ),
          const SizedBox(height: AxiomSpace.sm),
          PrimaryAction(
            label: _busy ? 'Sending to local worker' : 'Generate 3D preview',
            onPressed: enabled && !_busy ? _generate : null,
          ),
          const SizedBox(height: AxiomSpace.sm),
          const Text(
            'TripoSR • processed on this PC. First run downloads model weights; your photo stays local.',
          ),
        ],
      ],
    );
  }
}

class _GeneratedViewer extends StatefulWidget {
  const _GeneratedViewer({super.key, required this.bytes});
  final ByteData bytes;
  @override
  State<_GeneratedViewer> createState() => _GeneratedViewerState();
}

class _GeneratedViewerState extends State<_GeneratedViewer> {
  late final SpatialModelController _viewer = SpatialModelController(
    host: createModelViewerHost(),
    modelAsset: 'generated',
    components: const [],
    loadAsset: (_) async => widget.bytes,
    generated: true,
  )..addListener(_changed);
  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _viewer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      if (_viewer.phase == ModelPhase.failed ||
          _viewer.phase == ModelPhase.unsupported)
        Text(_viewer.message ?? 'Viewer unavailable')
      else
        SizedBox(
          height: 320,
          child: Stack(
            fit: StackFit.expand,
            children: [
              _viewer.host.view(),
              if (_viewer.phase != ModelPhase.ready)
                const ColoredBox(
                  color: Color(0xFF0D0F12),
                  child: LoadingState(label: 'Loading preview'),
                ),
            ],
          ),
        ),
      TextAction(
        label: 'Reset view',
        onPressed: _viewer.phase == ModelPhase.ready ? _viewer.resetView : null,
      ),
      const Text('Drag to orbit. Pinch or scroll to zoom.'),
    ],
  );
}
