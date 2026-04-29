import 'package:chicken_invaders/ui/overlays/game_over_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Buttons fire correct callbacks (mid-level mode)',
      (tester) async {
    var restart = 0;
    var menu = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GameOverOverlay(
            score: 1234,
            wave: 3,
            onRestart: () => restart++,
            onMenu: () => menu++,
          ),
        ),
      ),
    );
    expect(find.byKey(const ValueKey('game_over_restart_level')), findsOneWidget);
    expect(find.text('SCORE 1234'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('game_over_restart_level')));
    await tester.pump();
    expect(restart, 1);
    await tester.tap(find.byKey(const ValueKey('game_over_menu')));
    await tester.pump();
    expect(menu, 1);
  });

  testWidgets('Endless mode shows play again', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GameOverOverlay(
            score: 9000,
            wave: 12,
            endlessMode: true,
            onRestart: () {},
            onMenu: () {},
          ),
        ),
      ),
    );
    expect(find.byKey(const ValueKey('game_over_play_again')), findsOneWidget);
  });

  testWidgets('Initials prompt only appears for new high score', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GameOverOverlay(
            score: 200,
            wave: 1,
            qualifiesAsHighScore: false,
            onRestart: () {},
            onMenu: () {},
          ),
        ),
      ),
    );
    expect(find.byKey(const ValueKey('game_over_initials_field')), findsNothing);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GameOverOverlay(
            score: 9000,
            wave: 12,
            endlessMode: true,
            qualifiesAsHighScore: true,
            onSubmitInitials: (_) {},
            onRestart: () {},
            onMenu: () {},
          ),
        ),
      ),
    );
    expect(find.byKey(const ValueKey('game_over_initials_field')), findsOneWidget);
  });
}
