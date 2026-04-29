import 'package:chicken_invaders/game/game_state.dart';
import 'package:chicken_invaders/ui/overlays/hud_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('HUD reflects score and lives changes', (tester) async {
    final state = GameState();
    state.startLevel(levelId: 1, startingLives: 3);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: HudOverlay(state: state)),
      ),
    );
    expect(find.byKey(const ValueKey('hud_score')), findsOneWidget);
    expect(find.byKey(const ValueKey('hud_lives')), findsOneWidget);
    state.addScore(250);
    state.loseLife();
    await tester.pump();
    expect(find.text('SCORE 000250'), findsOneWidget);
    expect(find.text('LIVES 2'), findsOneWidget);
  });

  testWidgets('HUD pause button fires callback when provided',
      (tester) async {
    final state = GameState();
    var paused = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HudOverlay(
            state: state,
            onPause: () => paused++,
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('hud_pause_button')));
    await tester.pump();
    expect(paused, 1);
  });
}
