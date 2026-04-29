import 'package:chicken_invaders/models/level.dart';
import 'package:chicken_invaders/systems/level_manager.dart';
import 'package:chicken_invaders/ui/overlays/level_complete_overlay.dart';
import 'package:chicken_invaders/utils/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const level = Level(
    id: 1,
    name: 'Chicken Coop',
    theme: LevelTheme.pasture,
    waveCount: 5,
    boss: BossKind.giantChicken,
    music: MusicPaths.level1,
    background: 'background/pasture/',
  );

  testWidgets('renders score breakdown and fires callbacks', (tester) async {
    var continued = 0;
    var menu = 0;
    final summary = LevelCompleteSummary(
      level: level,
      killScore: 1500,
      livesBonus: 1500,
      timeBonus: 200,
      totalScore: 3200,
      coinClearBonus: 100,
      coinNoDeathBonus: 250,
      coinBossBonus: 500,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LevelCompleteOverlay(
            summary: summary,
            onContinue: () => continued++,
            onMenu: () => menu++,
          ),
        ),
      ),
    );
    expect(find.byKey(const ValueKey('level_complete_title')), findsOneWidget);
    expect(find.text('+850 COINS'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('level_complete_continue')));
    await tester.pump();
    expect(continued, 1);
    await tester.tap(find.byKey(const ValueKey('level_complete_menu')));
    await tester.pump();
    expect(menu, 1);
  });
}
