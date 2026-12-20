/// Every route the app can reach, in one place.
///
/// Paths are the single source of truth: `AxiomRoutes.session('abc')` builds
/// the string, `AxiomRouteMatch.parse` takes it apart again. Nothing else in
/// the app should concatenate a route by hand.
abstract final class AxiomRoutes {
  // P0 — primary destinations.
  static const String home = '/home';
  static const String workspace = '/workspace';
  static const String scan = '/scan';
  static const String scanReview = '/scan/review';
  static const String scanMatch = '/scan/match';
  static const String scanLive = '/scan/live';
  static const String sessions = '/sessions';
  static const String library = '/library';
  static const String settings = '/settings';

  // The preserved accelerometer demo from the scaffold.
  static const String pocket = '/pocket';
  static const String shared = '/shared';

  static String session(String id) => '/sessions/$id';
  static String sessionGuide(String id) => '/sessions/$id/guide';
  static String sessionDiagnosis(String id) => '/sessions/$id/diagnosis';
  static String sessionCompare(String id) => '/sessions/$id/compare';
  static String sessionShare(String id) => '/sessions/$id/share';
  static String sessionCircuit(String id) => '/sessions/$id/circuit';
  static String sessionMeasurement(String id) => '/sessions/$id/measurement';
  static String reference(String id) => '/library/$id';
  static String guide(String id) => '/library/guides/$id';
}

/// The four shell destinations. Scan is a route, not a tab body: tapping it
/// pushes the immersive camera over the shell.
enum AxiomTab {
  workspace(AxiomRoutes.workspace, 'Workspace'),
  scan(AxiomRoutes.scan, 'Scan'),
  sessions(AxiomRoutes.sessions, 'Sessions'),
  library(AxiomRoutes.library, 'Library');

  const AxiomTab(this.path, this.label);

  final String path;
  final String label;
}

/// What a path points at, once parsed.
enum AxiomRouteKind {
  home,
  workspace,
  scan,
  scanReview,
  scanMatch,
  scanLive,
  sessions,
  session,
  sessionGuide,
  sessionDiagnosis,
  sessionCompare,
  sessionShare,
  sessionCircuit,
  sessionMeasurement,
  library,
  reference,
  guide,
  settings,
  pocket,
  shared,
  unknown,
}

/// A parsed route: its kind plus whatever id the path carried.
class AxiomRouteMatch {
  const AxiomRouteMatch(this.kind, {this.id, required this.path});

  final AxiomRouteKind kind;
  final String? id;
  final String path;

  bool get isShellTab =>
      kind == AxiomRouteKind.workspace ||
      kind == AxiomRouteKind.sessions ||
      kind == AxiomRouteKind.library;

  /// The tab this route belongs under, so the shell keeps the right item lit.
  AxiomTab get tab => switch (kind) {
    AxiomRouteKind.sessions || AxiomRouteKind.session => AxiomTab.sessions,
    AxiomRouteKind.library ||
    AxiomRouteKind.reference ||
    AxiomRouteKind.guide => AxiomTab.library,
    _ => AxiomTab.workspace,
  };

  static AxiomRouteMatch parse(String? raw) {
    final path = (raw == null || raw.isEmpty || raw == '/')
        ? AxiomRoutes.home
        : raw;
    final parts = path
        .split('?')
        .first
        .split('/')
        .where((s) => s.isNotEmpty)
        .toList();

    AxiomRouteMatch at(AxiomRouteKind kind, [String? id]) =>
        AxiomRouteMatch(kind, id: id, path: path);

    if (parts.isEmpty) return at(AxiomRouteKind.home);

    switch (parts.first) {
      case 'home':
        return at(AxiomRouteKind.home);
      case 'workspace':
        return at(AxiomRouteKind.workspace);
      case 'settings':
        return at(AxiomRouteKind.settings);
      case 'pocket':
        return at(AxiomRouteKind.pocket);
      case 'shared':
        return at(AxiomRouteKind.shared);
      case 'scan':
        if (parts.length == 1) return at(AxiomRouteKind.scan);
        if (parts[1] == 'review') return at(AxiomRouteKind.scanReview);
        if (parts[1] == 'match') return at(AxiomRouteKind.scanMatch);
        if (parts[1] == 'live') return at(AxiomRouteKind.scanLive);
        return at(AxiomRouteKind.unknown);
      case 'sessions':
        if (parts.length == 1) return at(AxiomRouteKind.sessions);
        final id = parts[1];
        if (parts.length == 2) return at(AxiomRouteKind.session, id);
        return switch (parts[2]) {
          'guide' => at(AxiomRouteKind.sessionGuide, id),
          'diagnosis' => at(AxiomRouteKind.sessionDiagnosis, id),
          'compare' => at(AxiomRouteKind.sessionCompare, id),
          'share' => at(AxiomRouteKind.sessionShare, id),
          'circuit' => at(AxiomRouteKind.sessionCircuit, id),
          'measurement' => at(AxiomRouteKind.sessionMeasurement, id),
          _ => at(AxiomRouteKind.unknown, id),
        };
      case 'library':
        if (parts.length == 1) return at(AxiomRouteKind.library);
        if (parts[1] == 'guides') {
          return parts.length > 2
              ? at(AxiomRouteKind.guide, parts[2])
              : at(AxiomRouteKind.unknown);
        }
        return at(AxiomRouteKind.reference, parts[1]);
      default:
        return at(AxiomRouteKind.unknown);
    }
  }
}
