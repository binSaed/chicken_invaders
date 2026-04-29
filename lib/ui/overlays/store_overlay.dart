import 'package:flutter/material.dart';

import '../../game/game_config.dart';
import '../../models/cosmetic.dart';
import '../../models/upgrade.dart';
import '../../services/economy_service.dart';
import '../widgets/arcade_button.dart';
import '../widgets/pixel_text.dart';

class StoreOverlay extends StatefulWidget {
  const StoreOverlay({
    super.key,
    required this.economy,
    required this.onClose,
    this.onChanged,
  });

  final EconomyService economy;
  final VoidCallback onClose;
  final VoidCallback? onChanged;

  @override
  State<StoreOverlay> createState() => _StoreOverlayState();
}

class _StoreOverlayState extends State<StoreOverlay>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _refreshAfter(Future<void> Function() op) async {
    await op();
    if (mounted) setState(() {});
    widget.onChanged?.call();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withValues(alpha: 0.7),
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const PixelText('STORE', fontSize: 16, bold: true),
              PixelText(
                '¤ ${widget.economy.coins}',
                key: const ValueKey('store_coin_balance'),
                fontSize: 14,
                color: Colors.yellowAccent,
                bold: true,
              ),
            ],
          ),
          TabBar(
            controller: _tabs,
            labelColor: Colors.amberAccent,
            unselectedLabelColor: Colors.white70,
            tabs: const [
              Tab(key: ValueKey('store_tab_upgrades'), text: 'UPGRADES'),
              Tab(key: ValueKey('store_tab_cosmetics'), text: 'COSMETICS'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: [
                _UpgradesTab(
                  economy: widget.economy,
                  onBuy: (k) => _refreshAfter(() => widget.economy.buyUpgrade(k).then((_) {})),
                ),
                _CosmeticsTab(
                  economy: widget.economy,
                  onBuy: (k) => _refreshAfter(() async {
                    await widget.economy.buyCosmetic(k);
                  }),
                  onEquip: (slot, k) => _refreshAfter(() async {
                    await widget.economy.equip(slot, k);
                  }),
                ),
              ],
            ),
          ),
          ArcadeButton(
            key: const ValueKey('store_close'),
            label: 'BACK',
            onPressed: widget.onClose,
          ),
        ],
      ),
    );
  }
}

class _UpgradesTab extends StatelessWidget {
  const _UpgradesTab({required this.economy, required this.onBuy});

  final EconomyService economy;
  final void Function(UpgradeKind kind) onBuy;

  @override
  Widget build(BuildContext context) {
    return ListView(
      key: const ValueKey('store_upgrades_list'),
      children: [
        for (final kind in UpgradeKind.values)
          _UpgradeCard(
            kind: kind,
            tier: economy.upgradeTier(kind),
            coins: economy.coins,
            onBuy: () => onBuy(kind),
          ),
      ],
    );
  }
}

class _UpgradeCard extends StatelessWidget {
  const _UpgradeCard({
    required this.kind,
    required this.tier,
    required this.coins,
    required this.onBuy,
  });

  final UpgradeKind kind;
  final int tier;
  final int coins;
  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context) {
    final spec = kUpgradeSpecs[kind]!;
    final atMax = tier >= GameConfig.maxUpgradeTier;
    final nextCost = atMax ? null : costForTier(tier + 1);
    final canAfford = nextCost != null && coins >= nextCost;
    final id = upgradeKindToString(kind);

    return Container(
      key: ValueKey('store_item_$id'),
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.indigo.shade900,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PixelText(spec.name, fontSize: 13, bold: true),
                PixelText(spec.description,
                    fontSize: 10, color: Colors.white70),
                PixelText('Tier $tier / ${GameConfig.maxUpgradeTier}',
                    fontSize: 10, color: Colors.amberAccent),
              ],
            ),
          ),
          if (atMax)
            const PixelText('MAX', fontSize: 12, color: Colors.greenAccent)
          else
            ArcadeButton(
              key: ValueKey('store_buy_button_$id'),
              label: '¤$nextCost',
              minWidth: 80,
              enabled: canAfford,
              onPressed: onBuy,
            ),
        ],
      ),
    );
  }
}

class _CosmeticsTab extends StatelessWidget {
  const _CosmeticsTab({
    required this.economy,
    required this.onBuy,
    required this.onEquip,
  });

  final EconomyService economy;
  final void Function(CosmeticKind kind) onBuy;
  final void Function(CosmeticSlot slot, CosmeticKind kind) onEquip;

  @override
  Widget build(BuildContext context) {
    return ListView(
      key: const ValueKey('store_cosmetics_list'),
      children: [
        for (final spec in kCosmetics.values)
          if (!spec.defaultUnlocked)
            _CosmeticCard(
              spec: spec,
              owned: economy.isOwned(spec.kind),
              equipped: economy.equipped(spec.slot) == spec.kind,
              coins: economy.coins,
              onBuy: () => onBuy(spec.kind),
              onEquip: () => onEquip(spec.slot, spec.kind),
            ),
      ],
    );
  }
}

class _CosmeticCard extends StatelessWidget {
  const _CosmeticCard({
    required this.spec,
    required this.owned,
    required this.equipped,
    required this.coins,
    required this.onBuy,
    required this.onEquip,
  });

  final CosmeticSpec spec;
  final bool owned;
  final bool equipped;
  final int coins;
  final VoidCallback onBuy;
  final VoidCallback onEquip;

  @override
  Widget build(BuildContext context) {
    final id = cosmeticKindToString(spec.kind);
    final canAfford = coins >= spec.effectiveCost();
    return Container(
      key: ValueKey('store_item_$id'),
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.indigo.shade900,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 40,
            height: 40,
            child: CustomPaint(
              painter: CosmeticPreviewPainter(slot: spec.slot, color: spec.color),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PixelText(spec.name, fontSize: 13, bold: true),
                PixelText(
                  equipped
                      ? 'EQUIPPED'
                      : owned
                          ? 'OWNED'
                          : '¤${spec.effectiveCost()}',
                  fontSize: 10,
                  color: equipped
                      ? Colors.greenAccent
                      : owned
                          ? Colors.amberAccent
                          : Colors.white70,
                ),
              ],
            ),
          ),
          if (!owned)
            ArcadeButton(
              key: ValueKey('store_buy_button_$id'),
              label: 'BUY',
              minWidth: 80,
              enabled: canAfford,
              onPressed: onBuy,
            )
          else
            ArcadeButton(
              key: ValueKey('store_equip_button_$id'),
              label: equipped ? 'EQUIPPED' : 'EQUIP',
              minWidth: 80,
              enabled: !equipped,
              onPressed: onEquip,
            ),
        ],
      ),
    );
  }
}

class CosmeticPreviewPainter extends CustomPainter {
  CosmeticPreviewPainter({required this.slot, required this.color});

  final CosmeticSlot slot;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (slot == CosmeticSlot.ship) {
      _paintShip(canvas, size);
    } else {
      _paintBullet(canvas, size);
    }
  }

  void _paintShip(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final hullDark = Color.lerp(color, Colors.black, 0.5) ?? color;
    final hullLight = Color.lerp(color, Colors.white, 0.4) ?? color;

    final wingPath = Path()
      ..moveTo(0, h * 0.62)
      ..lineTo(w * 0.32, h * 0.45)
      ..lineTo(w * 0.32, h * 0.92)
      ..lineTo(w * 0.05, h)
      ..close();
    final wingPath2 = Path()
      ..moveTo(w, h * 0.62)
      ..lineTo(w * 0.68, h * 0.45)
      ..lineTo(w * 0.68, h * 0.92)
      ..lineTo(w * 0.95, h)
      ..close();
    final wingPaint = Paint()..color = hullDark;
    canvas.drawPath(wingPath, wingPaint);
    canvas.drawPath(wingPath2, wingPaint);

    final tipPaint = Paint()..color = const Color(0xFFE53935);
    canvas.drawCircle(Offset(w * 0.05, h * 0.95), w * 0.06, tipPaint);
    canvas.drawCircle(Offset(w * 0.95, h * 0.95), w * 0.06, tipPaint);

    final hullPath = Path()
      ..moveTo(w * 0.5, h * 0.05)
      ..quadraticBezierTo(w * 0.85, h * 0.4, w * 0.78, h * 0.85)
      ..lineTo(w * 0.5, h * 0.95)
      ..lineTo(w * 0.22, h * 0.85)
      ..quadraticBezierTo(w * 0.15, h * 0.4, w * 0.5, h * 0.05)
      ..close();
    final hullPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [hullLight, color, hullDark],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(hullPath, hullPaint);

    canvas.drawCircle(
      Offset(w * 0.5, h * 0.42),
      w * 0.16,
      Paint()..color = const Color(0xFFE0F7FA),
    );
    canvas.drawCircle(
      Offset(w * 0.46, h * 0.38),
      w * 0.05,
      Paint()..color = Colors.white.withValues(alpha: 0.85),
    );

    final noseTip = Path()
      ..moveTo(w * 0.5, 0)
      ..lineTo(w * 0.55, h * 0.12)
      ..lineTo(w * 0.45, h * 0.12)
      ..close();
    canvas.drawPath(noseTip, Paint()..color = const Color(0xFFFFEE58));
  }

  void _paintBullet(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final glowPaint = Paint()
      ..color = color.withValues(alpha: 0.5)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.32, h * 0.08, w * 0.36, h * 0.84),
        Radius.circular(w * 0.18),
      ),
      glowPaint,
    );

    final corePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white,
          color,
          color.withValues(alpha: 0.6),
        ],
      ).createShader(Rect.fromLTWH(w * 0.4, h * 0.1, w * 0.2, h * 0.8));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.4, h * 0.1, w * 0.2, h * 0.8),
        const Radius.circular(3),
      ),
      corePaint,
    );

    canvas.drawRect(
      Rect.fromLTWH(w * 0.46, h * 0.12, w * 0.08, h * 0.76),
      Paint()..color = Colors.white,
    );

    final sparkPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.9);
    canvas.drawCircle(Offset(w * 0.5, h * 0.05), w * 0.05, sparkPaint);
  }

  @override
  bool shouldRepaint(covariant CosmeticPreviewPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.slot != slot;
  }
}
