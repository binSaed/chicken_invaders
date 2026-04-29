import 'package:flutter/material.dart';

import '../../models/settings.dart';
import '../widgets/arcade_button.dart';
import '../widgets/pixel_text.dart';

class SettingsOverlay extends StatefulWidget {
  const SettingsOverlay({
    super.key,
    required this.initial,
    required this.onClose,
    required this.onChanged,
  });

  final GameSettings initial;
  final VoidCallback onClose;
  final void Function(GameSettings settings) onChanged;

  @override
  State<SettingsOverlay> createState() => _SettingsOverlayState();
}

class _SettingsOverlayState extends State<SettingsOverlay> {
  late double _music;
  late double _sfx;
  late bool _muted;

  @override
  void initState() {
    super.initState();
    _music = widget.initial.musicVolume;
    _sfx = widget.initial.sfxVolume;
    _muted = widget.initial.muted;
  }

  void _emit() {
    widget.onChanged(GameSettings(
      musicVolume: _music,
      sfxVolume: _sfx,
      muted: _muted,
      controlScheme: widget.initial.controlScheme,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withValues(alpha: 0.55),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PixelText(
            'SETTINGS',
            fontSize: 16,
            color: Colors.amberAccent,
            bold: true,
          ),
          const SizedBox(height: 16),
          const PixelText('Music volume', fontSize: 12),
          Slider(
            key: const ValueKey('settings_music_volume'),
            value: _music,
            onChanged: (v) {
              setState(() => _music = v);
              _emit();
            },
          ),
          const PixelText('SFX volume', fontSize: 12),
          Slider(
            key: const ValueKey('settings_sfx_volume'),
            value: _sfx,
            onChanged: (v) {
              setState(() => _sfx = v);
              _emit();
            },
          ),
          SwitchListTile(
            key: const ValueKey('settings_mute_toggle'),
            title: const PixelText('Mute', fontSize: 12),
            value: _muted,
            onChanged: (v) {
              setState(() => _muted = v);
              _emit();
            },
          ),
          const SizedBox(height: 12),
          Center(
            child: ArcadeButton(
              key: const ValueKey('settings_close'),
              label: 'BACK',
              onPressed: widget.onClose,
            ),
          ),
        ],
      ),
    );
  }
}
