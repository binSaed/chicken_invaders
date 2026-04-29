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
  });

  final EconomyService economy;
  final VoidCallback onClose;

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
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: spec.color,
              borderRadius: BorderRadius.circular(4),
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
