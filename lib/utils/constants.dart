class GameConstants {
  static const double worldWidth = 360;
  static const double worldHeight = 640;
}

class Overlays {
  static const String mainMenu = 'main_menu';
  static const String levelSelect = 'level_select';
  static const String hud = 'hud';
  static const String pauseMenu = 'pause_menu';
  static const String gameOver = 'game_over';
  static const String levelComplete = 'level_complete';
  static const String store = 'store';
  static const String settings = 'settings';
  static const String highScores = 'high_scores';
}

class AssetPaths {
  static const String shipDefault = 'player/ship_default.png';
  static const String bulletDefault = 'player/bullet_default.png';

  static const String chickenBlue = 'enemies/chicken_blue.png';
  static const String chickenRed = 'enemies/chicken_red.png';
  static const String chickenYellow = 'enemies/chicken_yellow.png';
  static const String egg = 'enemies/egg.png';
  static const String bossGiantChicken = 'enemies/boss_giant_chicken.png';
  static const String bossArmoredHen = 'enemies/boss_armored_hen.png';
  static const String bossMothership = 'enemies/boss_mothership.png';

  static const String powerupRapidFire = 'powerups/rapid_fire.png';
  static const String powerupMultiShot = 'powerups/multi_shot.png';
  static const String powerupBomb = 'powerups/bomb.png';
  static const String powerupExtraLife = 'powerups/extra_life.png';

  static const String coin = 'ui/coin.png';
}

class SfxPaths {
  static const String laser = 'sfx/laser.wav';
  static const String hit = 'sfx/hit.wav';
  static const String chickenDie = 'sfx/chicken_die.wav';
  static const String eggThrow = 'sfx/egg_throw.wav';
  static const String playerExplode = 'sfx/player_explode.wav';
  static const String powerup = 'sfx/powerup.wav';
  static const String coin = 'sfx/coin.wav';
  static const String purchase = 'sfx/purchase.wav';
  static const String click = 'sfx/click.wav';
  static const String levelComplete = 'sfx/level_complete.wav';
}

class MusicPaths {
  static const String menu = 'music/menu.wav';
  static const String level1 = 'music/level1.wav';
  static const String level2 = 'music/level2.wav';
  static const String level3 = 'music/level3.wav';
  static const String boss = 'music/boss.wav';
}
