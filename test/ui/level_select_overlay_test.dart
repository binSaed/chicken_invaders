import 'package:chicken_invaders/ui/overlays/level_select_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Locked level cards do not fire their callback', (tester) async {
    var lastSelected = -1;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LevelSelectOverlay(
            unlockedLevelIds: const {1},
            bestScores: const {1: 100},
            onSelect: (id) => lastSelected = id,
            onBack: () {},
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('level_select_card_2')));
    await tester.pump();
    expect(lastSelected, -1);
    await tester.tap(find.byKey(const ValueKey('level_select_card_1')));
    await tester.pump();
    expect(lastSelected, 1);
  });
}
