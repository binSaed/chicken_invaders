import 'package:flutter/material.dart';

import '../../systems/level_manager.dart';
import '../widgets/arcade_button.dart';
import '../widgets/pixel_text.dart';

class LevelCompleteOverlay extends StatelessWidget {
  const LevelCompleteOverlay({
    super.key,
    required this.summary,
    required this.onContinue,
    required this.onMenu,
    this.onStore,
  });

  final LevelCompleteSummary summary;
  final VoidCallback onContinue;
  final VoidCallback onMenu;
  final VoidCallback? onStore;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withValues(alpha: 0.78),
      alignment: Alignment.center,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 280),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.indigo.shade900,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.amberAccent, width: 2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: PixelText(
                  'LEVEL COMPLETE',
                  key: const ValueKey('level_complete_title'),
                  fontSize: 16,
                  color: Colors.amberAccent,
                  bold: true,
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: PixelText(
                  summary.level.name,
                  fontSize: 12,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 14),
              _row('KILLS', summary.killScore),
              _row('LIVES BONUS', summary.livesBonus),
              _row('TIME BONUS', summary.timeBonus),
              const Divider(color: Colors.white24, height: 22),
              _row('TOTAL', summary.totalScore, highlight: true),
              const SizedBox(height: 14),
              PixelText(
                '+${summary.totalCoinBonus} COINS',
                key: const ValueKey('level_complete_coins'),
                fontSize: 12,
                color: Colors.yellowAccent,
              ),
              const SizedBox(height: 18),
              Center(
                child: ArcadeButton(
                  key: const ValueKey('level_complete_continue'),
                  label: 'CONTINUE',
                  onPressed: onContinue,
                ),
              ),
              const SizedBox(height: 8),
              if (onStore != null)
                Center(
                  child: ArcadeButton(
                    key: const ValueKey('level_complete_store_button'),
                    label: 'STORE',
                    color: Colors.amber.shade700,
                    onPressed: onStore,
                  ),
                ),
              if (onStore != null) const SizedBox(height: 8),
              Center(
                child: ArcadeButton(
                  key: const ValueKey('level_complete_menu'),
                  label: 'MAIN MENU',
                  color: Colors.grey.shade700,
                  onPressed: onMenu,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(String label, int value, {bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          PixelText(
            label,
            fontSize: 11,
            color: highlight ? Colors.amberAccent : Colors.white,
            bold: highlight,
          ),
          PixelText(
            value.toString().padLeft(6, ' '),
            fontSize: 11,
            color: highlight ? Colors.amberAccent : Colors.white,
            bold: highlight,
          ),
        ],
      ),
    );
  }
}
