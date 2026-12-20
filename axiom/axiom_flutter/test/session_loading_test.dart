import 'package:axiom/core/domain/domain.dart';
import 'package:axiom/app/axiom_app.dart';
import 'package:axiom/core/ports/ports.dart';
import 'package:axiom/core/preview/preview_repositories.dart';
import 'package:axiom/core/providers.dart';
import 'package:axiom_client/axiom_client.dart' as api;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'screens_test.dart' show pumpApp;
import 'evidence_board_test.dart' show FakeGateway;

class AccountWorkspaceGateway extends FakeGateway {
  @override
  Future<List<api.WorkspaceSummary>> mine() async => [
    api.WorkspaceSummary(
      id: 1,
      name: 'Private workspace Alpha',
      role: 'owner',
      isOwner: true,
      memberCount: 1,
    ),
  ];
}

class TestAccount extends InspectionAccount {
  @override
  String? build() => 'test-account';
  void signOut() => state = null;
}

class FailingSessions extends PreviewSessionRepository {
  int reads = 0;
  @override
  Future<InspectionSession> session(String id) async {
    reads++;
    throw const AxiomFailure(
      'Connection unavailable.',
      kind: FailureKind.offline,
    );
  }
}

void main() {
  testWidgets('shared workspace details disappear on account sign-out', (
    tester,
  ) async {
    final gateway = AccountWorkspaceGateway();
    addTearDown(gateway.events.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          inspectionAccountProvider.overrideWith(TestAccount.new),
          workspaceGatewayProvider.overrideWith(
            (ref) =>
                ref.watch(inspectionAccountProvider) == null ? null : gateway,
          ),
        ],
        child: const AxiomApp(),
      ),
    );
    await tester.pumpAndSettle();
    tester.state<NavigatorState>(find.byType(Navigator)).pushNamed('/shared');
    await tester.pumpAndSettle();
    expect(find.text('Private workspace Alpha'), findsOneWidget);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(Navigator)),
    );
    (container.read(inspectionAccountProvider.notifier) as TestAccount)
        .signOut();
    await tester.pumpAndSettle();
    expect(find.text('Private workspace Alpha'), findsNothing);
    expect(find.text('Sign in to share package evidence'), findsOneWidget);
  });
  testWidgets('missing deep link stops loading and offers sign-in and exit', (
    tester,
  ) async {
    final nav = await pumpApp(tester);
    nav.pushNamed('/sessions/missing');
    await tester.pumpAndSettle();
    expect(find.text('Opening the session'), findsNothing);
    expect(find.text('Session unavailable while signed out'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
    await tester.tap(find.text('Back to sessions'));
    await tester.pumpAndSettle();
    expect(find.text('Session unavailable while signed out'), findsNothing);
  });

  testWidgets('missing signed-in session handles subsequent sign-out', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          referenceRepositoryProvider.overrideWithValue(
            PreviewReferenceRepository(latency: Duration.zero),
          ),
          sessionRepositoryProvider.overrideWith((ref) {
            final repo = PreviewSessionRepository(seed: []);
            ref.onDispose(repo.dispose);
            return repo;
          }),
          inspectionAccountProvider.overrideWith(TestAccount.new),
        ],
        child: const AxiomApp(),
      ),
    );
    await tester.pumpAndSettle();
    final nav = tester.state<NavigatorState>(find.byType(Navigator));
    final container = ProviderScope.containerOf(
      tester.element(find.byType(Navigator)),
    );
    nav.pushNamed('/sessions/missing');
    await tester.pumpAndSettle();
    expect(find.text('Session not found'), findsOneWidget);
    (container.read(inspectionAccountProvider.notifier) as TestAccount)
        .signOut();
    await tester.pumpAndSettle();
    expect(find.text('Session unavailable while signed out'), findsOneWidget);
  });

  test('session failures are not automatically retried', () async {
    final repo = FailingSessions();
    final container = ProviderContainer(
      overrides: [
        sessionRepositoryProvider.overrideWithValue(repo),
        sessionsProvider.overrideWith((ref) => const Stream.empty()),
      ],
    );
    addTearDown(container.dispose);
    addTearDown(repo.dispose);
    final sub = container.listen(sessionProvider('missing'), (_, _) {});
    addTearDown(sub.close);
    await expectLater(
      container.read(sessionProvider('missing').future),
      throwsA(isA<AxiomFailure>()),
    );
    // The initial sessions stream emits once, which can invalidate the detail.
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final count = repo.reads;
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(repo.reads, count);
    expect(container.read(sessionProvider('missing')).hasError, isTrue);
    container.invalidate(sessionProvider('missing'));
    await expectLater(
      container.read(sessionProvider('missing').future),
      throwsA(isA<AxiomFailure>()),
    );
    expect(repo.reads, count + 1);
  });
}
