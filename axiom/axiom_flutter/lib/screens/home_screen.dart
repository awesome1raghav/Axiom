import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/routes.dart';
import '../controllers/choreography_controller.dart';
import '../controllers/sculpture_controller.dart';
import '../core/continuity.dart';
import '../core/theme.dart';
import '../services/access_service.dart';
import '../widgets/begin_section.dart';
import '../widgets/capabilities_section.dart';
import '../widgets/header.dart';
import '../widgets/hero_section.dart';
import '../widgets/page_surface.dart';
import '../widgets/systems_section.dart';

/// The whole landing page: one scroll surface, one persistent stage behind it,
/// and one controller translating position into the object's composition.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  final ScrollController _scroll = ScrollController();

  final GlobalKey _contentKey = GlobalKey();
  final List<GlobalKey> _sectionKeys = List.generate(4, (_) => GlobalKey());
  final List<GlobalKey> _strataKeys = List.generate(3, (_) => GlobalKey());
  final GlobalKey _heroTitleKey = GlobalKey();

  final List<FocusNode> _ledgerFocus = List.generate(
    3,
    (i) => FocusNode(debugLabel: 'capability-$i'),
  );
  final FocusNode _emailFocus = FocusNode(debugLabel: 'work-email');

  late final SculptureController _sculpture = SculptureController(vsync: this);
  late final ChoreographyController _choreography = ChoreographyController(
    vsync: this,
    sculpture: _sculpture,
  );

  AxiomMetrics? _metrics;
  bool _started = false;
  double _lastShelf = -1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    registerSculptureView();
    _scroll.addListener(_onScroll);
    _sculpture.addListener(_onSculptureState);
    _choreography.addListener(_onChoreography);
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scroll.removeListener(_onScroll);
    _sculpture.removeListener(_onSculptureState);
    _choreography.removeListener(_onChoreography);
    _scroll.dispose();
    _choreography.dispose();
    _sculpture.dispose();
    for (final node in _ledgerFocus) {
      node.dispose();
    }
    _emailFocus.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final onScreen =
        state != AppLifecycleState.hidden && state != AppLifecycleState.paused;
    _sculpture.setVisible(onScreen);
  }

  void _onSculptureState() => setState(() {});

  void _onChoreography() {
    if (mounted) setState(() {});
  }

  void _onScroll() {
    _choreography.setScroll(_scroll.position.pixels);
    _pushAnchors();
  }

  // ---- measurement -------------------------------------------------------

  /// Section mid-points, the art lane for each chapter and the connector
  /// anchors, all recomputed whenever layout could have moved.
  void _measure() {
    if (!mounted) return;
    final metrics = _metrics;
    if (metrics == null) return;

    final contentBox =
        _contentKey.currentContext?.findRenderObject() as RenderBox?;
    if (contentBox == null || !contentBox.hasSize) return;

    final centers = <double>[];
    for (final key in _sectionKeys) {
      final box = key.currentContext?.findRenderObject() as RenderBox?;
      if (box == null || !box.hasSize) return;
      final top = box.localToGlobal(Offset.zero, ancestor: contentBox).dy;
      final centre = top + box.size.height / 2;
      if (!centre.isFinite) return;
      centers.add(centre);
    }

    final viewport = metrics.h - metrics.shelf;
    _choreography.setGeometry(
      centers: centers,
      frames: _framesFor(metrics),
      viewportHeight: viewport,
    );
    _pushAnchors();

    if (!_started) {
      _started = true;
      _sculpture
          .start(compact: metrics.compact, reduced: _choreography.reduced)
          .then((_) {
            if (!mounted) return;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _measure();
              _sculpture.setCapability(_choreography.capability);
              _sculpture.jump(_choreography.progress);
            });
          });
    }
  }

  /// The art lane per chapter. Compact keeps one fixed gallery band below the
  /// header for every section, so the object never hands over at a smaller
  /// size than it arrived at.
  List<Rect> _framesFor(AxiomMetrics m) {
    if (m.compact) {
      final gallery = Rect.fromLTRB(20, 76, m.w - 20, 76 + m.galleryHeight);
      return List<Rect>.filled(4, gallery);
    }

    final pad = math.max(
      24.0,
      (m.w - math.min(1680.0, m.w)) / 2 + math.min(76.0, m.w * .044),
    );
    final top = m.header + 24;

    var heroRight = m.w * .48;
    final titleBox =
        _heroTitleKey.currentContext?.findRenderObject() as RenderBox?;
    if (titleBox != null && titleBox.hasSize) {
      final origin = titleBox.localToGlobal(Offset.zero);
      final edge = origin.dx + titleBox.size.width + 36;
      if (edge.isFinite) heroRight = math.max(heroRight, edge);
    }

    final raw = <Rect>[
      Rect.fromLTRB(heroRight, top, m.w - pad, m.h - 64),
      Rect.fromLTRB(m.w * .47, top, m.w - pad, m.h - 68),
      Rect.fromLTRB(m.w * .49, top, m.w - pad, m.h - 64),
      Rect.fromLTRB(m.w * .47, top, m.w - pad, m.h - 100),
    ];
    return [for (final rect in raw) visibleFrame(rect, m.w, m.h, top)];
  }

  void _pushAnchors() {
    final m = _metrics;
    if (m == null || m.compact) {
      _choreography.setAnchors(const []);
      return;
    }
    final anchors = <Offset>[];
    for (final key in _strataKeys) {
      final box = key.currentContext?.findRenderObject() as RenderBox?;
      if (box == null || !box.hasSize) {
        _choreography.setAnchors(const []);
        return;
      }
      final origin = box.localToGlobal(Offset.zero);
      // Before the first paint the transform to the view can be degenerate.
      // A non-finite anchor would reach the projector as NaN, so wait a frame.
      if (!origin.dx.isFinite || !origin.dy.isFinite) {
        _choreography.setAnchors(const []);
        return;
      }
      anchors.add(
        Offset(
          origin.dx + box.size.width + 14,
          origin.dy + box.size.height / 2,
        ),
      );
    }
    _choreography.setAnchors(anchors);
  }

  // ---- navigation --------------------------------------------------------

  Future<void> _goTo(int index, {FocusNode? focusAfter}) async {
    if (!_scroll.hasClients) return;
    final target = _choreography
        .offsetForSection(index)
        .clamp(0.0, _scroll.position.maxScrollExtent);
    if (_choreography.reduced) {
      _scroll.jumpTo(target);
    } else {
      await _scroll.animateTo(
        target,
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeInOutCubic,
      );
    }
    if (!mounted) return;
    focusAfter?.requestFocus();
  }

  void _openCapability(int index) {
    _choreography.selectCapability(index, pulse: false);
    _goTo(2, focusAfter: _ledgerFocus[index]);
  }

  void _onThreadTap(int index) {
    _sculpture.release(index);
    if (index == 0) {
      _goTo(1);
    } else {
      _openCapability(index);
    }
  }

  // ---- pointer -----------------------------------------------------------

  void _onPointerHover(PointerHoverEvent event) {
    final m = _metrics;
    if (m == null || m.compact) return;
    if (_choreography.reduced || _choreography.activeIndex == 3) return;
    if (event.kind != PointerDeviceKind.mouse) return;
    _sculpture.setPointer(
      event.position.dx / m.w * 2 - 1,
      event.position.dy / m.h * 2 - 1,
    );
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final metrics = AxiomMetrics(media.size, liveSculpture: _sculpture.ready);
    final reduced = media.disableAnimations;

    if (_metrics != metrics || _lastShelf != metrics.shelf) {
      final sizeChanged = _metrics?.size != metrics.size;
      final compactChanged = _metrics?.compact != metrics.compact;
      _metrics = metrics;
      _lastShelf = metrics.shelf;
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (compactChanged) _sculpture.resize(compact: metrics.compact);
        if (sizeChanged) _measure();
      });
    }
    if (reduced != _choreography.reduced) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) _choreography.setReduced(reduced);
      });
    }

    final palette = AxiomPalette.lerp(_choreography.darkAmount);
    final live = _sculpture.ready;
    final sectionHeight = math.max(320.0, metrics.h - metrics.shelf);
    final active = _choreography.activeIndex;

    return AxiomTheme(
      palette: palette,
      metrics: metrics,
      child: Builder(
        builder: (context) => Listener(
          onPointerSignal: (_) {},
          child: MouseRegion(
            onHover: _onPointerHover,
            onExit: (_) => _sculpture.setPointer(0, 0),
            child: Stack(
              children: [
                // The page itself, painted in Dart so nothing in the stage
                // layer can ever cover the interface.
                Positioned.fill(
                  child: PageSurface(dark: _choreography.darkAmount),
                ),

                // The persistent stage: one canvas, one scene, behind
                // everything, for the life of the page.
                Positioned.fill(
                  child: IgnorePointer(
                    child: SculptureStage(),
                  ),
                ),

                Positioned(
                  top: metrics.shelf,
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: ClipRect(
                    child: RawScrollbar(
                      controller: _scroll,
                      thumbColor: palette.muted.withValues(alpha: .35),
                      radius: const Radius.circular(3),
                      thickness: 6,
                      child: SingleChildScrollView(
                        controller: _scroll,
                        child: Column(
                          key: _contentKey,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            KeyedSubtree(
                              key: _sectionKeys[0],
                              child: HeroSection(
                                height: sectionHeight,
                                live: live,
                                animate: !reduced && active == 0,
                                titleKey: _heroTitleKey,
                                onExplore: () => _goTo(1),
                                onTalk: () => _goTo(3, focusAfter: _emailFocus),
                                onThread: _onThreadTap,
                                onThreadEnter: _sculpture.pulse,
                                onThreadExit: _sculpture.release,
                              ),
                            ),
                            KeyedSubtree(
                              key: _sectionKeys[1],
                              child: SystemsSection(
                                height: sectionHeight,
                                live: live,
                                rowKeys: _strataKeys,
                              ),
                            ),
                            KeyedSubtree(
                              key: _sectionKeys[2],
                              child: CapabilitiesSection(
                                height: sectionHeight,
                                live: live,
                                capability: _choreography.capability,
                                focusNodes: _ledgerFocus,
                                onSelect: _choreography.selectCapability,
                                onEnter: _sculpture.pulse,
                                onExit: _sculpture.release,
                              ),
                            ),
                            KeyedSubtree(
                              key: _sectionKeys[3],
                              child: BeginSection(
                                height: sectionHeight,
                                live: live,
                                service: ref.watch(accessServiceProvider),
                                emailFocus: _emailFocus,
                                onNavigate: (i) => _goTo(i),
                                onHome: () => _goTo(0),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: SiteHeader(
                    activeIndex: active,
                    onNavigate: (i) => _goTo(i),
                    onOpenPreview: () =>
                        Navigator.of(context).pushNamed(AxiomRoutes.workspace),
                    onHome: () => _goTo(0),
                  ),
                ),

                if (!metrics.mid)
                  Positioned(
                    right: math.max(18, metrics.pad * .4),
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: SectionIndexRail(
                        activeIndex: active,
                        onNavigate: (i) => _goTo(i),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
