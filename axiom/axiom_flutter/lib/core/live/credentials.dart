import '../answers/answer_service.dart';
import '../ports/ports.dart';
import 'live_voice.dart';

/// Gets credentials for one Live session.
///
/// First choice: a single-use token from the AXIOM server, which keeps the
/// long-lived Gemini key in its own configuration. Only if the server
/// cannot issue one does it fall back to a key the user typed into
/// Settings for this run, a development convenience labelled as such.
Future<LiveCredential> loadLiveCredential({
  required AssistGateway? gateway,
  String? developmentKey,
}) async {
  String serverProblem = 'The AXIOM server could not be reached.';
  if (gateway != null) {
    try {
      return LiveCredential.token(await gateway.liveToken());
    } on AxiomFailure catch (failure) {
      serverProblem = failure.message;
    }
  }
  final key = developmentKey?.trim();
  if (key != null && key.isNotEmpty) return LiveCredential.key(key);
  throw LiveCredentialUnavailable(
    '$serverProblem Add a geminiApiKey password to the AXIOM server, or for '
    'development only, a Gemini key in Settings → AI services. Labels keep '
    'working without it.',
  );
}
