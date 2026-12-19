import 'package:axiom_client/axiom_client.dart' show Client;
import 'package:flutter/services.dart' show TextInputAction;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import '../../app/routes.dart';
import '../../app/tokens.dart';
import '../../core/answers/answer_service.dart';
import '../../core/domain/domain.dart';
import '../../core/providers.dart';
import '../../shared/failure_text.dart';
import '../../shared/widgets/actions.dart';
import '../../shared/widgets/axiom_scaffold.dart';
import '../../shared/widgets/fields.dart';
import '../../shared/widgets/states.dart';

/// F09 — Settings.
class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  var _signingOut = false;
  String? _signOutError;

  Future<void> _signOut(Client client) async {
    setState(() {
      _signingOut = true;
      _signOutError = null;
    });
    try {
      final revoked = await client.auth.signOutDevice();
      if (mounted && !revoked) {
        setState(
          () => _signOutError =
              'Signed out on this device. The server did not confirm revocation.',
        );
      }
    } on Exception {
      if (mounted) {
        setState(() => _signOutError = 'Could not sign out. Try again.');
      }
    } finally {
      if (mounted) setState(() => _signingOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;
    final t = context.ax.text;
    final settings = ref.watch(settingsProvider);
    final controller = ref.read(settingsProvider.notifier);
    final capabilities = ref.watch(capabilitiesProvider);
    final client = ref.watch(inspectionClientProvider);
    final signedIn = ref.watch(inspectionAccountProvider) != null;
    final gutter = AxiomSpace.gutter(MediaQuery.sizeOf(context).width);
    final systemReducedMotion = MediaQuery.disableAnimationsOf(context);

    return AxiomScaffold(
      topBar: AxiomTopBar(
        title: 'Settings',
        onBack: () => Navigator.of(context).maybePop(),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(gutter, AxiomSpace.lg, gutter, gutter),
        children: [
          const SectionHeader(title: 'Your data'),
          StatusBanner(
            title: signedIn
                ? 'Private account storage'
                : capabilities.voice == CapabilityState.notBuilt
                ? 'Nothing leaves this device'
                : 'Signed-out inspection storage',
            message: signedIn
                ? 'Session details, questions and observations are saved to your account. '
                      'Photos stay here unless you send one for visual search. Signed-out drafts stay separate.'
                : 'Signed-out sessions stay in memory until you close the app. '
                      'Sign in to save new sessions to your account.',
          ),
          if (capabilities.voice != CapabilityState.notBuilt) ...[
            const SizedBox(height: AxiomSpace.sm),
            Text(
              'Your device or browser may process dictation online.',
              style: t.bodySmall,
            ),
          ],
          if (client != null) ...[
            const SizedBox(height: AxiomSpace.md),
            SecondaryAction(
              label: signedIn
                  ? 'Sign out of this device'
                  : 'Sign in to save sessions',
              expand: true,
              onPressed: _signingOut
                  ? null
                  : signedIn
                  ? () => _signOut(client)
                  : () => Navigator.of(context).push(
                      PageRouteBuilder<void>(
                        pageBuilder: (context, _, _) => AxiomScaffold(
                          topBar: AxiomTopBar(
                            title: 'AXIOM account',
                            onBack: () => Navigator.of(context).maybePop(),
                          ),
                          body: ListView(
                            padding: EdgeInsets.all(gutter),
                            children: [
                              SignInWidget(
                                client: client,
                                onAuthenticated: () {
                                  if (context.mounted) {
                                    Navigator.of(context).maybePop();
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
            ),
            if (_signOutError case final message?)
              InlineError(title: 'Account status', message: message),
          ],
          const SizedBox(height: AxiomSpace.xxl),
          const SectionHeader(title: 'Display and motion'),
          AxiomToggleRow(
            label: 'Reduce motion',
            value: settings.reduceMotion || systemReducedMotion,
            enabled: !systemReducedMotion,
            description: systemReducedMotion
                ? 'Already on, because your device asks for reduced motion.'
                : 'Transitions and the loading sweep hold still.',
            onChanged: controller.setReduceMotion,
          ),
          AxiomToggleRow(
            label: 'Higher contrast',
            value: settings.highContrast,
            description: 'Stronger hairlines and darker body text.',
            onChanged: controller.setHighContrast,
          ),
          AxiomToggleRow(
            label: 'Show evidence badges',
            value: settings.showEvidenceBadges,
            description:
                'Where each claim came from, printed next to it. Turning '
                'this off hides the labels, not the limits.',
            onChanged: controller.setShowEvidenceBadges,
          ),
          const SizedBox(height: AxiomSpace.lg),
          Text(
            'Preferences apply to this run of the app. Nothing is saved yet.',
            style: t.bodySmall.copyWith(color: c.caution),
          ),
          const SizedBox(height: AxiomSpace.xxl),

          const _AnswerServicePanel(),
          const SizedBox(height: AxiomSpace.xxl),

          const SectionHeader(
            title: 'What this build can do',
            caption: 'Listed as it is, not as it is meant to be.',
          ),
          Container(
            decoration: BoxDecoration(
              borderRadius: AxiomRadius.card,
              border: Border.all(color: c.lineSoft),
            ),
            padding: const EdgeInsets.symmetric(horizontal: AxiomSpace.lg),
            child: Column(
              children: [
                for (final (name, state) in <(String, CapabilityState)>[
                  ('Reference library', capabilities.referenceCatalogue),
                  ('Saved sessions', capabilities.sessionStorage),
                  ('Camera', capabilities.camera),
                  ('Object recognition', capabilities.recognition),
                  ('3D models', capabilities.spatialModel),
                  ('Answers', capabilities.answers),
                  ('Voice', capabilities.voice),
                  ('Measurements', capabilities.measurement),
                  ('Cloud sync', capabilities.cloudSync),
                  ('Collaboration', capabilities.collaboration),
                ])
                  _CapabilityRow(name: name, state: state),
              ],
            ),
          ),
          const SizedBox(height: AxiomSpace.xxl),

          const SectionHeader(title: 'Also in this app'),
          SecondaryAction(
            label: 'AXIOM Pocket Lab',
            expand: true,
            onPressed: () =>
                Navigator.of(context).pushNamed(AxiomRoutes.pocket),
          ),
          const SizedBox(height: AxiomSpace.sm),
          Text(
            'The accelerometer tilt challenge, kept from the earlier build.',
            style: t.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _CapabilityRow extends StatelessWidget {
  const _CapabilityRow({required this.name, required this.state});

  final String name;
  final CapabilityState state;

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;
    final t = context.ax.text;

    final tint = switch (state) {
      CapabilityState.ready => c.success,
      CapabilityState.sample => c.caution,
      CapabilityState.needsPermission => c.caution,
      CapabilityState.unavailable => c.caution,
      CapabilityState.notBuilt => c.inkFaint,
    };

    return Semantics(
      label: '$name, ${state.label}',
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(vertical: AxiomSpace.md),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: c.lineSoft)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(name, style: t.body),
            const SizedBox(height: 2),
            Text(
              state.label.toUpperCase(),
              style: t.label.copyWith(color: tint),
            ),
          ],
        ),
      ),
    );
  }
}

/// Keeps verified provider connections for the current run.
class _AnswerServicePanel extends ConsumerStatefulWidget {
  const _AnswerServicePanel();

  @override
  ConsumerState<_AnswerServicePanel> createState() =>
      _AnswerServicePanelState();
}

class _AnswerServicePanelState extends ConsumerState<_AnswerServicePanel> {
  final TextEditingController _key = TextEditingController();
  AnswerProvider _selected = AnswerProvider.gemini;
  bool _checking = false;
  String? _error;

  Future<void> _connect() async {
    final key = _key.text.trim();
    final gateway = ref.read(assistGatewayProvider);
    if (_checking || gateway == null) return;
    if (key.isEmpty) {
      setState(() => _error = 'Enter an API key for ${_selected.label}.');
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    final selected = _selected;
    setState(() {
      _checking = true;
      _error = null;
    });
    try {
      await gateway.check(selected, key);
      if (!mounted) return;
      ref.read(answerServiceProvider.notifier).connect(selected, key);
      _key.clear();
    } catch (error) {
      if (mounted) setState(() => _error = messageFor(error));
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  @override
  void dispose() {
    _key.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ax.text;
    final config = ref.watch(answerServiceProvider);
    final gateway = ref.watch(assistGatewayProvider);
    final controller = ref.read(answerServiceProvider.notifier);
    final connected = config.keyFor(_selected) != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader(
          title: 'AI services',
          caption:
              'Photo questions use Gemini automatically. Choose Gemini or Groq for text. Google Lens finds similar images.',
        ),
        AxiomChoiceChips(
          options: AnswerProvider.values.map((p) => p.label).toList(),
          selected: _selected.label,
          includeAll: false,
          onSelect: (label) {
            if (label == null || _checking) return;
            FocusManager.instance.primaryFocus?.unfocus();
            _key.clear();
            setState(() {
              _selected = AnswerProvider.values.firstWhere(
                (p) => p.label == label,
              );
              _error = null;
            });
          },
        ),
        const SizedBox(height: AxiomSpace.md),
        if (config.isConfigured)
          StatusBanner(
            title: 'Text answers use ${config.provider.label}',
            tone: BannerTone.accent,
            message:
                'Text questions use this provider. Photo questions send the image and question to your Gemini connection.',
          ),
        if (config.isConfigured) const SizedBox(height: AxiomSpace.md),
        if (connected) ...[
          Text('${_selected.label} connection verified.', style: t.body),
          const SizedBox(height: AxiomSpace.md),
          if (_selected.answersQuestions && config.provider != _selected) ...[
            PrimaryAction(
              label: 'Use for text answers',
              expand: true,
              onPressed: () => controller.use(_selected),
            ),
            const SizedBox(height: AxiomSpace.sm),
          ],
          SecondaryAction(
            label: 'Disconnect and forget the key',
            expand: true,
            onPressed: () => controller.disconnect(_selected),
          ),
        ] else ...[
          Text(
            'Enter a private API key. AXIOM keeps it in memory during this run '
            'and uses Serverpod to contact the selected service.',
            style: t.bodyMuted,
          ),
          const SizedBox(height: AxiomSpace.md),
          AxiomTextField(
            key: ValueKey(_selected),
            controller: _key,
            hint: '${_selected.label} API key',
            semanticLabel: 'Answer service API key',
            obscureText: true,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _connect(),
          ),
          if (_error case final message?) ...[
            const SizedBox(height: AxiomSpace.sm),
            StatusBanner(message: message, tone: BannerTone.caution),
          ],
          const SizedBox(height: AxiomSpace.md),
          PrimaryAction(
            label: _checking ? 'Checking connection' : 'Check and connect',
            expand: true,
            onPressed: _checking || gateway == null ? null : _connect,
          ),
        ],
      ],
    );
  }
}
