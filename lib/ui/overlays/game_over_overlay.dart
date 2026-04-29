import 'package:flutter/material.dart';

import '../widgets/arcade_button.dart';
import '../widgets/pixel_text.dart';

class GameOverOverlay extends StatelessWidget {
  const GameOverOverlay({
    super.key,
    required this.score,
    required this.wave,
    required this.onRestart,
    required this.onMenu,
    this.endlessMode = false,
    this.qualifiesAsHighScore = false,
    this.initialsSubmitted = false,
    this.onSubmitInitials,
  });

  final int score;
  final int wave;
  final VoidCallback onRestart;
  final VoidCallback onMenu;
  final bool endlessMode;
  final bool qualifiesAsHighScore;
  final bool initialsSubmitted;
  final void Function(String initials)? onSubmitInitials;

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
            color: Colors.red.shade900,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.amberAccent, width: 2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PixelText(
                'GAME OVER',
                key: const ValueKey('game_over_title'),
                fontSize: 18,
                color: Colors.amberAccent,
                bold: true,
              ),
              const SizedBox(height: 14),
              PixelText('SCORE $score', fontSize: 12),
              if (endlessMode) PixelText('WAVE $wave', fontSize: 12),
              const SizedBox(height: 14),
              if (initialsSubmitted)
                Column(
                  key: const ValueKey('game_over_score_saved'),
                  children: const [
                    PixelText(
                      'SCORE SAVED ✓',
                      fontSize: 12,
                      color: Colors.greenAccent,
                      bold: true,
                    ),
                    SizedBox(height: 8),
                  ],
                )
              else if (qualifiesAsHighScore && onSubmitInitials != null)
                _InitialsField(
                  onSubmit: (v) => onSubmitInitials!(v),
                ),
              const SizedBox(height: 14),
              if (endlessMode)
                ArcadeButton(
                  key: const ValueKey('game_over_play_again'),
                  label: 'PLAY AGAIN',
                  onPressed: onRestart,
                )
              else
                ArcadeButton(
                  key: const ValueKey('game_over_restart_level'),
                  label: 'RESTART LEVEL',
                  onPressed: onRestart,
                ),
              const SizedBox(height: 8),
              ArcadeButton(
                key: const ValueKey('game_over_menu'),
                label: 'MAIN MENU',
                color: Colors.grey.shade700,
                onPressed: onMenu,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InitialsField extends StatefulWidget {
  const _InitialsField({required this.onSubmit});

  final void Function(String initials) onSubmit;

  @override
  State<_InitialsField> createState() => _InitialsFieldState();
}

class _InitialsFieldState extends State<_InitialsField> {
  final _controller = TextEditingController(text: 'AAA');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const PixelText('NEW HIGH SCORE!', fontSize: 12, color: Colors.amberAccent),
        const SizedBox(height: 8),
        SizedBox(
          width: 120,
          child: TextField(
            key: const ValueKey('game_over_initials_field'),
            controller: _controller,
            maxLength: 3,
            textAlign: TextAlign.center,
            decoration: const InputDecoration(
              counterText: '',
              border: OutlineInputBorder(),
            ),
            onSubmitted: widget.onSubmit,
          ),
        ),
        const SizedBox(height: 4),
        ArcadeButton(
          key: const ValueKey('game_over_submit_initials'),
          label: 'SUBMIT',
          minWidth: 120,
          onPressed: () => widget.onSubmit(_controller.text.toUpperCase()),
        ),
      ],
    );
  }
}
