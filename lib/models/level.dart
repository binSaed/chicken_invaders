enum LevelTheme { pasture, clouds, space }

enum BossKind { giantChicken, armoredHen, mothership }

class Level {
  const Level({
    required this.id,
    required this.name,
    required this.theme,
    required this.waveCount,
    required this.boss,
    required this.music,
    required this.background,
  });

  final int id;
  final String name;
  final LevelTheme theme;
  final int waveCount;
  final BossKind boss;
  final String music;
  final String background;
}
