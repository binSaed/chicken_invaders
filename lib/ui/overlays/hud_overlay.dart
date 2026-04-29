import 'dart:async';

import 'package:flutter/material.dart';

import '../../game/chicken_invaders_game.dart';
import '../../game/game_state.dart';
import '../widgets/pixel_text.dart';

class HudOverlay extends StatefulWidget {
  const HudOverlay({
    super.key,
    required this.state,
    this.game,
    this.onPause,
  });

  final GameState state;
  final ChickenInvadersGame? game;
  final VoidCallback? onPause;

  @override
  State<HudOverlay> createState() => _HudOverlayState();
}

class _HudOverlayState extends State<HudOverlay> {
  Timer? _bossTicker;

  @override
  void initState() {
    super.initState();
    widget.state.addListener(_onStateChanged);
    _bossTicker = Timer.periodic(const Duration(milliseconds: 80), (_) {
      if (!mounted) return;
      if (widget.game?.levelManager?.activeBoss != null) setState(() {});
    });
  }

  @override
  void dispose() {
    widget.state.removeListener(_onStateChanged);
    _bossTicker?.cancel();
    super.dispose();
  }

  void _onStateChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final boss = widget.game?.levelManager?.activeBoss;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Stack(
          children: [
            if (boss != null)
              Align(
                alignment: Alignment.topCenter,
                child: _BossHpBar(ratio: boss.hpRatio),
              ),
            Align(
              alignment: Alignment.topLeft,
              child: Column(
                key: const ValueKey('hud_left_column'),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PixelText(
                    'SCORE ${state.score.toString().padLeft(6, '0')}',
                    key: const ValueKey('hud_score'),
                    fontSize: 12,
                    color: Colors.white,
                    bold: true,
                  ),
                  const SizedBox(height: 4),
                  PixelText(
                    'LIVES ${state.lives}',
                    key: const ValueKey('hud_lives'),
                    fontSize: 11,
                    color: Colors.amberAccent,
                  ),
                ],
              ),
            ),
            Align(
              alignment: Alignment.topRight,
              child: Column(
                key: const ValueKey('hud_right_column'),
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (state.currentLevel > 0)
                    PixelText(
                      'LVL ${state.currentLevel}',
                      key: const ValueKey('hud_level_name'),
                      fontSize: 10,
                      color: Colors.lightBlueAccent,
                    ),
                  if (state.currentWave > 0) ...[
                    const SizedBox(height: 4),
                    PixelText(
                      'WAVE ${state.currentWave}',
                      key: const ValueKey('hud_wave'),
                      fontSize: 10,
                      color: Colors.tealAccent,
                    ),
                  ],
                  const SizedBox(height: 4),
                  PixelText(
                    '¤ ${state.coins}',
                    key: const ValueKey('hud_coins'),
                    fontSize: 10,
                    color: Colors.yellowAccent,
                  ),
                ],
              ),
            ),
            if (widget.onPause != null)
              Align(
                alignment: Alignment.bottomRight,
                child: IconButton(
                  key: const ValueKey('hud_pause_button'),
                  onPressed: widget.onPause,
                  icon: const Icon(
                    Icons.pause_circle,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _BossHpBar extends StatelessWidget {
  const _BossHpBar({required this.ratio});

  final double ratio;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('hud_boss_hp_bar'),
      width: 200,
      height: 14,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.white, width: 1),
        color: Colors.black,
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: ratio.clamp(0, 1),
          child: Container(color: Colors.redAccent),
        ),
      ),
    );
  }
}
