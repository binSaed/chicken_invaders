import '../../models/level.dart';
import '../../utils/constants.dart';

const List<Level> kLevels = <Level>[
  Level(
    id: 1,
    name: 'Chicken Coop',
    theme: LevelTheme.pasture,
    waveCount: 5,
    boss: BossKind.giantChicken,
    music: MusicPaths.level1,
    background: 'background/pasture/',
  ),
  Level(
    id: 2,
    name: 'Sky Patrol',
    theme: LevelTheme.clouds,
    waveCount: 5,
    boss: BossKind.armoredHen,
    music: MusicPaths.level2,
    background: 'background/clouds/',
  ),
  Level(
    id: 3,
    name: 'Mothership',
    theme: LevelTheme.space,
    waveCount: 5,
    boss: BossKind.mothership,
    music: MusicPaths.level3,
    background: 'background/space/',
  ),
];

Level levelById(int id) =>
    kLevels.firstWhere((l) => l.id == id, orElse: () => kLevels.first);
