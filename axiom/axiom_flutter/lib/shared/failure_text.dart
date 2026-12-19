import '../core/ports/ports.dart';

/// Turns anything thrown by a repository into a sentence worth reading.
///
/// Repository failures already carry a message written for the person, so
/// they pass straight through. Anything else is admitted as unexplained
/// rather than dressed up with a code the reader cannot act on.
String messageFor(Object error) {
  if (error is AxiomFailure) return error.message;
  return 'Something went wrong here, and the reason was not clear enough to '
      'be worth showing you.';
}
