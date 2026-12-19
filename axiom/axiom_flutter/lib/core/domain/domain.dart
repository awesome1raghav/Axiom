/// The vocabulary the whole app shares.
///
/// Nothing in here knows about widgets, Riverpod or Serverpod. Everything is
/// immutable, and every type that can be unknown says so rather than
/// defaulting to something flattering.
library;

export 'capabilities.dart';
export 'evidence.dart';
export 'reference.dart';
export 'session.dart';
export 'viewer.dart';
export 'workflows.dart';
