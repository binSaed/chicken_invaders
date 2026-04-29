import 'package:flutter/material.dart';

import '../../models/high_score.dart';
import '../widgets/arcade_button.dart';
import '../widgets/pixel_text.dart';

class HighScoresOverlay extends StatelessWidget {
  const HighScoresOverlay({
    super.key,
    required this.endlessScores,
    required this.levelBestScores,
    required this.onClose,
  });

  final List<HighScore> endlessScores;
  final Map<int, int> levelBestScores;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Container(
        color: Colors.black.withValues(alpha: 0.6),
        alignment: Alignment.center,
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const PixelText(
              'HIGH SCORES',
              fontSize: 16,
              color: Colors.amberAccent,
              bold: true,
            ),
            const SizedBox(height: 12),
            const TabBar(
              labelColor: Colors.white,
              tabs: [
                Tab(text: 'PER LEVEL'),
                Tab(text: 'ENDLESS'),
              ],
            ),
            SizedBox(
              height: 280,
              child: TabBarView(
                children: [
                  _LevelBestList(scores: levelBestScores),
                  _EndlessList(scores: endlessScores),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ArcadeButton(
              key: const ValueKey('high_scores_close'),
              label: 'BACK',
              onPressed: onClose,
            ),
          ],
        ),
      ),
    );
  }
}

class _LevelBestList extends StatelessWidget {
  const _LevelBestList({required this.scores});

  final Map<int, int> scores;

  @override
  Widget build(BuildContext context) {
    final entries = scores.entries.toList()..sort((a, b) => a.key.compareTo(b.key));
    if (entries.isEmpty) {
      return const Center(
        child: PixelText('NO SCORES YET', fontSize: 12, color: Colors.white70),
      );
    }
    return ListView(
      key: const ValueKey('high_scores_levels_list'),
      children: [
        for (final e in entries)
          ListTile(
            title: PixelText('Level ${e.key}', fontSize: 12),
            trailing: PixelText('${e.value}', fontSize: 12),
          ),
      ],
    );
  }
}

class _EndlessList extends StatelessWidget {
  const _EndlessList({required this.scores});

  final List<HighScore> scores;

  @override
  Widget build(BuildContext context) {
    if (scores.isEmpty) {
      return const Center(
        child: PixelText('NO RUNS YET', fontSize: 12, color: Colors.white70),
      );
    }
    return ListView(
      key: const ValueKey('high_scores_endless_list'),
      children: [
        for (var i = 0; i < scores.length; i++)
          ListTile(
            leading: PixelText('${i + 1}.', fontSize: 12),
            title: PixelText(scores[i].name, fontSize: 12),
            trailing: PixelText('${scores[i].score}', fontSize: 12),
            subtitle: PixelText('Wave ${scores[i].wave}',
                fontSize: 10, color: Colors.white70),
          ),
      ],
    );
  }
}
