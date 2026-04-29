import 'package:flutter/material.dart';

import '../widgets/pixel_text.dart';

class WaveBannerOverlay extends StatelessWidget {
  const WaveBannerOverlay({super.key, required this.waveIndex});

  final int waveIndex;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.65),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: Colors.amberAccent, width: 1.5),
          ),
          child: PixelText(
            'WAVE $waveIndex',
            key: const ValueKey('wave_banner'),
            fontSize: 18,
            color: Colors.amberAccent,
            bold: true,
          ),
        ),
      ),
    );
  }
}
