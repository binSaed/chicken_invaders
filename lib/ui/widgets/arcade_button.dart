import 'package:flutter/material.dart';

import 'pixel_text.dart';

class ArcadeButton extends StatelessWidget {
  const ArcadeButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.enabled = true,
    this.color,
    this.minWidth = 200,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool enabled;
  final Color? color;
  final double minWidth;

  @override
  Widget build(BuildContext context) {
    final c = color ?? Colors.deepPurpleAccent;
    return SizedBox(
      width: minWidth,
      child: ElevatedButton(
        onPressed: enabled ? onPressed : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: c,
          disabledBackgroundColor: Colors.white12,
          disabledForegroundColor: Colors.white38,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        child: PixelText(
          label,
          fontSize: 13,
          color: enabled ? Colors.white : Colors.white38,
          bold: true,
        ),
      ),
    );
  }
}
