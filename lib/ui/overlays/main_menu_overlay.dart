import 'package:flutter/material.dart';

import '../widgets/arcade_button.dart';
import '../widgets/pixel_text.dart';

class MainMenuOverlay extends StatelessWidget {
  const MainMenuOverlay({
    super.key,
    required this.coins,
    required this.endlessUnlocked,
    required this.onPlay,
    required this.onEndless,
    required this.onStore,
    required this.onSettings,
    required this.onHighScores,
  });

  final int coins;
  final bool endlessUnlocked;
  final VoidCallback onPlay;
  final VoidCallback onEndless;
  final VoidCallback onStore;
  final VoidCallback onSettings;
  final VoidCallback onHighScores;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.black.withValues(alpha: 0.0),
            Colors.black.withValues(alpha: 0.45),
            Colors.black.withValues(alpha: 0.0),
          ],
          stops: const [0.0, 0.5, 1.0],
        ),
      ),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Align(
            alignment: Alignment.topRight,
            child: PixelText(
              '¤ $coins',
              key: const ValueKey('hud_coins_main_menu'),
              fontSize: 14,
              color: Colors.yellowAccent,
              bold: true,
            ),
          ),
          const SizedBox(height: 14),
          PixelText(
            'CHICKEN INVADERS',
            key: const ValueKey('main_menu_title'),
            fontSize: 22,
            color: Colors.amberAccent,
            bold: true,
          ),
          const SizedBox(height: 24),
          ArcadeButton(
            key: const ValueKey('main_menu_play_button'),
            label: 'PLAY',
            onPressed: onPlay,
          ),
          const SizedBox(height: 8),
          ArcadeButton(
            key: const ValueKey('main_menu_endless_button'),
            label: 'ENDLESS MODE',
            enabled: endlessUnlocked,
            onPressed: onEndless,
          ),
          const SizedBox(height: 8),
          ArcadeButton(
            key: const ValueKey('main_menu_store_button'),
            label: 'STORE',
            color: Colors.amber.shade700,
            onPressed: onStore,
          ),
          const SizedBox(height: 8),
          ArcadeButton(
            key: const ValueKey('main_menu_settings_button'),
            label: 'SETTINGS',
            color: Colors.grey.shade700,
            onPressed: onSettings,
          ),
          const SizedBox(height: 8),
          ArcadeButton(
            key: const ValueKey('main_menu_high_scores_button'),
            label: 'HIGH SCORES',
            color: Colors.grey.shade700,
            onPressed: onHighScores,
          ),
        ],
      ),
    );
  }
}
