import 'package:chicken_invaders/models/settings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('GameSettings', () {
    test('defaults are sensible', () {
      final s = GameSettings();
      expect(s.musicVolume, closeTo(0.7, 0.001));
      expect(s.sfxVolume, closeTo(0.8, 0.001));
      expect(s.muted, false);
      expect(s.controlScheme, ControlScheme.auto);
    });

    test('mute overrides effective volumes', () {
      final s = GameSettings(musicVolume: 0.4, sfxVolume: 0.6, muted: true);
      expect(s.effectiveMusicVolume(), 0);
      expect(s.effectiveSfxVolume(), 0);
    });

    test('JSON round-trip', () {
      final s = GameSettings(
        musicVolume: 0.3,
        sfxVolume: 0.9,
        muted: true,
        controlScheme: ControlScheme.keyboard,
      );
      final back = GameSettings.fromJson(s.toJson());
      expect(back.musicVolume, 0.3);
      expect(back.sfxVolume, 0.9);
      expect(back.muted, true);
      expect(back.controlScheme, ControlScheme.keyboard);
    });
  });
}
