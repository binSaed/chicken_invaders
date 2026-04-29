import 'package:chicken_invaders/ui/overlays/pause_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Pause overlay buttons fire the right callbacks',
      (tester) async {
    var resume = 0;
    var restart = 0;
    var menu = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PauseOverlay(
            onResume: () => resume++,
            onRestart: () => restart++,
            onMenu: () => menu++,
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('pause_resume_button')));
    await tester.tap(find.byKey(const ValueKey('pause_restart_level_button')));
    await tester.tap(find.byKey(const ValueKey('pause_menu_button')));
    await tester.pump();
    expect(resume, 1);
    expect(restart, 1);
    expect(menu, 1);
  });
}
