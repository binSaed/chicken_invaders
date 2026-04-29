import 'package:flame/components.dart';

import '../../game/game_config.dart';
import '../powerups/powerup_types.dart';
import 'player_ship.dart';

class PowerupEffectController extends Component {
  PowerupEffectController({
    required this.player,
    required this.kind,
    double? duration,
  }) : duration = duration ?? specForKind(kind).duration;

  final PlayerShip player;
  final PowerupKind kind;
  final double duration;

  double _remaining = 0;

  double get remaining => _remaining;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _remaining = duration;
    _apply();
  }

  void _apply() {
    switch (kind) {
      case PowerupKind.rapidFire:
        player.applyRapidFire(GameConfig.rapidFireMultiplier);
        break;
      case PowerupKind.multiShot:
        player.applyMultiShot(GameConfig.multiShotCount);
        break;
      case PowerupKind.bomb:
      case PowerupKind.extraLife:
        break;
    }
  }

  void _revert() {
    switch (kind) {
      case PowerupKind.rapidFire:
        player.clearRapidFire();
        break;
      case PowerupKind.multiShot:
        player.clearMultiShot();
        break;
      case PowerupKind.bomb:
      case PowerupKind.extraLife:
        break;
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (duration <= 0) {
      removeFromParent();
      return;
    }
    _remaining -= dt;
    if (_remaining <= 0) {
      _revert();
      removeFromParent();
    }
  }

  @override
  void onRemove() {
    _revert();
    super.onRemove();
  }
}
