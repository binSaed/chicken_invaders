import 'package:flutter/material.dart';

import '../../game/levels/level_definitions.dart';
import '../../models/level.dart';
import '../widgets/arcade_button.dart';
import '../widgets/pixel_text.dart';

class LevelSelectOverlay extends StatelessWidget {
  const LevelSelectOverlay({
    super.key,
    required this.unlockedLevelIds,
    required this.bestScores,
    required this.onSelect,
    required this.onBack,
  });

  final Set<int> unlockedLevelIds;
  final Map<int, int> bestScores;
  final void Function(int levelId) onSelect;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withValues(alpha: 0.55),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const PixelText(
            'SELECT LEVEL',
            fontSize: 16,
            color: Colors.amberAccent,
            bold: true,
          ),
          const SizedBox(height: 16),
          ...kLevels.map((level) => _LevelCard(
                level: level,
                unlocked: unlockedLevelIds.contains(level.id),
                best: bestScores[level.id] ?? 0,
                onTap: () => onSelect(level.id),
              )),
          const SizedBox(height: 16),
          ArcadeButton(
            key: const ValueKey('level_select_back'),
            label: 'BACK',
            color: Colors.grey.shade700,
            onPressed: onBack,
          ),
        ],
      ),
    );
  }
}

class _LevelCard extends StatelessWidget {
  const _LevelCard({
    required this.level,
    required this.unlocked,
    required this.best,
    required this.onTap,
  });

  final Level level;
  final bool unlocked;
  final int best;
  final VoidCallback onTap;

  Color get _accent {
    switch (level.theme) {
      case LevelTheme.pasture:
        return Colors.lightGreen;
      case LevelTheme.clouds:
        return Colors.lightBlueAccent;
      case LevelTheme.space:
        return Colors.deepPurpleAccent;
    }
  }

  @override
  Widget build(BuildContext context) {
    final card = Container(
      width: 240,
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: unlocked ? _accent : Colors.white24,
          width: 2,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _accent.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(6),
            ),
            alignment: Alignment.center,
            child: PixelText('${level.id}',
                fontSize: 18, color: Colors.white, bold: true),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PixelText(level.name, fontSize: 12, bold: true),
                PixelText('Best $best', fontSize: 10, color: Colors.white70),
              ],
            ),
          ),
          if (!unlocked)
            const Icon(Icons.lock, color: Colors.white54, size: 18),
        ],
      ),
    );
    return InkWell(
      key: ValueKey('level_select_card_${level.id}'),
      onTap: unlocked ? onTap : null,
      child: card,
    );
  }
}
