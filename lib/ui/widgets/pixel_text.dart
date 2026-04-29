import 'package:flutter/material.dart';

class PixelText extends StatelessWidget {
  const PixelText(
    this.text, {
    super.key,
    this.fontSize = 14,
    this.color = Colors.white,
    this.bold = false,
    this.textAlign,
  });

  final String text;
  final double fontSize;
  final Color color;
  final bool bold;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: textAlign,
      style: TextStyle(
        fontFamily: 'monospace',
        fontSize: fontSize,
        color: color,
        fontWeight: bold ? FontWeight.bold : FontWeight.w500,
        letterSpacing: 1.2,
      ),
    );
  }
}
