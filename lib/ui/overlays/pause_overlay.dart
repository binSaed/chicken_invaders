import 'package:flutter/material.dart';

import '../widgets/arcade_button.dart';
import '../widgets/pixel_text.dart';

class PauseOverlay extends StatelessWidget {
  const PauseOverlay({
    super.key,
    required this.onResume,
    required this.onRestart,
    required this.onMenu,
  });

  final VoidCallback onResume;
  final VoidCallback onRestart;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withValues(alpha: 0.55),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const PixelText(
            'PAUSED',
            fontSize: 18,
            color: Colors.amberAccent,
            bold: true,
          ),
          const SizedBox(height: 16),
          ArcadeButton(
            key: const ValueKey('pause_resume_button'),
            label: 'RESUME',
            onPressed: onResume,
          ),
          const SizedBox(height: 8),
          ArcadeButton(
            key: const ValueKey('pause_restart_level_button'),
            label: 'RESTART LEVEL',
            color: Colors.deepOrangeAccent,
            onPressed: onRestart,
          ),
          const SizedBox(height: 8),
          ArcadeButton(
            key: const ValueKey('pause_menu_button'),
            label: 'MAIN MENU',
            color: Colors.grey.shade700,
            onPressed: onMenu,
          ),
        ],
      ),
    );
  }
}
