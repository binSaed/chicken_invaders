enum ControlScheme { auto, touch, keyboard, mouse }

ControlScheme controlSchemeFromString(String value) {
  switch (value) {
    case 'touch':
      return ControlScheme.touch;
    case 'keyboard':
      return ControlScheme.keyboard;
    case 'mouse':
      return ControlScheme.mouse;
    case 'auto':
    default:
      return ControlScheme.auto;
  }
}

String controlSchemeToString(ControlScheme value) {
  switch (value) {
    case ControlScheme.touch:
      return 'touch';
    case ControlScheme.keyboard:
      return 'keyboard';
    case ControlScheme.mouse:
      return 'mouse';
    case ControlScheme.auto:
      return 'auto';
  }
}

class GameSettings {
  GameSettings({
    this.musicVolume = 0.7,
    this.sfxVolume = 0.8,
    this.muted = false,
    this.controlScheme = ControlScheme.auto,
  });

  double musicVolume;
  double sfxVolume;
  bool muted;
  ControlScheme controlScheme;

  double effectiveMusicVolume() => muted ? 0 : musicVolume;
  double effectiveSfxVolume() => muted ? 0 : sfxVolume;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'musicVolume': musicVolume,
        'sfxVolume': sfxVolume,
        'muted': muted,
        'controlScheme': controlSchemeToString(controlScheme),
      };

  factory GameSettings.fromJson(Map<String, dynamic> json) {
    return GameSettings(
      musicVolume: (json['musicVolume'] as num?)?.toDouble() ?? 0.7,
      sfxVolume: (json['sfxVolume'] as num?)?.toDouble() ?? 0.8,
      muted: json['muted'] as bool? ?? false,
      controlScheme: controlSchemeFromString(
        json['controlScheme'] as String? ?? 'auto',
      ),
    );
  }
}
