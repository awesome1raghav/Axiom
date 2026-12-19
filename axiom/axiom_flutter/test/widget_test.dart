import 'package:axiom/features/pocket/pocket_screen.dart';
import 'package:axiom/features/pocket/pocket_state.dart';
import 'package:axiom/services/access_service.dart';
import 'package:axiom_client/axiom_client.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

void main() {
  testWidgets('unsupported platforms can view and refresh shared rankings', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final client = Client('http://127.0.0.1:8080/')
      ..authSessionManager = FlutterAuthSessionManager();
    var reads = 0;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          serverpodClientProvider.overrideWithValue(client),
          scoreboardProvider.overrideWith((ref) async {
            reads++;
            return [
              MotionStanding(
                runId: 14,
                points: 820,
                completedAt: DateTime.utc(2026),
              ),
            ];
          }),
        ],
        child: const MaterialApp(home: PocketScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Run 014'), findsOneWidget);
    expect(find.text('820 pts'), findsOneWidget);
    expect(find.text('Start ranked run'), findsNothing);
    final refresh = find.byTooltip('Refresh rankings');
    await tester.ensureVisible(refresh);
    await tester.pump();
    await tester.tap(refresh);
    await tester.pumpAndSettle();
    expect(reads, 2);
  });
}
