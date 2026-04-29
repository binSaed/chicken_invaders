class GameConfig {
  static const double playerBaseSpeed = 200;
  static const double playerSpeedTierBonus = 0.075;
  static const double playerWidth = 36;
  static const double playerHeight = 36;
  static const double playerHitboxScale = 0.7;

  static const double bulletSpeed = 460;
  static const double bulletWidth = 4;
  static const double bulletHeight = 14;

  static const double playerBaseFireCooldown = 0.30;
  static const double playerFireCooldownTierMultiplier = 0.125;

  static const int playerBaseDamage = 1;
  static const int playerDamageTierBonus = 0;

  static const int startingLives = 3;

  static const double chickenWidth = 32;
  static const double chickenHeight = 32;
  static const double chickenBaseSpeed = 35;
  static const double chickenSpeedPerWave = 8;
  static const double chickenSpeedPerLevel = 20;

  static const double eggSpeed = 140;
  static const double eggWidth = 10;
  static const double eggHeight = 14;
  static const double chickenEggDropChance = 0.0009;
  static const double eggDropChancePerWave = 0.0003;
  static const double eggDropChancePerLevel = 0.0006;

  static const double powerupSpeed = 90;
  static const double powerupSize = 30;
  static const double powerupDropChance = 0.10;
  static const double powerupDuration = 10;

  static const double rapidFireMultiplier = 0.5;
  static const int multiShotCount = 3;
  static const double multiShotSpread = 0.25;

  static const double formationStepDown = 16;
  static const double formationEdgePadding = 16;

  static const double waveBannerDurationSeconds = 2.0;

  static const int chickenScoreValue = 100;
  static const int bossScoreValue = 2000;

  static const int coinPerKill = 1;
  static const int coinClearBonus = 100;
  static const int coinNoDeathBonus = 250;
  static const int coinBossBonus = 500;

  static const int cosmeticPrice = 500;
  static const List<int> upgradeTierCosts = [0, 100, 250, 500, 1000];
  static const int maxUpgradeTier = 5;

  static const double bossBaseHp = 60;
  static const double bossHpPerLevel = 30;
  static const double bossHpPerEndlessWave = 6;
  static const double bossWidth = 96;
  static const double bossHeight = 80;

  static const double invulnerabilityDurationSeconds = 1.5;

  static const double screenShakeDuration = 0.18;
  static const double screenShakeMagnitude = 6;

  static int eggDropRollResolution = 1000;
}
