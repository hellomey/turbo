import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/ports.dart';
import '../../profile/application/profile_controller.dart';
import '../application/cosmetics_controller.dart';
import '../domain/cosmetic_models.dart';

/// Skins and frames: frames for your avatar ring, lamp skins, themes and Study Map skins. Points and Sparks buy
/// things here; level, trophy and Season Pass items unlock by their rule. Sparks are only ever bought with money and
/// never win prizes, and this screen says so.
class CosmeticsScreen extends ConsumerStatefulWidget {
  const CosmeticsScreen({super.key});

  @override
  ConsumerState<CosmeticsScreen> createState() => _CosmeticsScreenState();
}

class _CosmeticsScreenState extends ConsumerState<CosmeticsScreen> {
  String? _kind;

  Future<void> _buy(CosmeticItemView item, CosmeticCatalogueView cat) async {
    final toast = HmToast.of(context);
    if (item.paidWithSparks) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (_) => _SparksConfirm(item: item, balance: cat.sparks),
      );
      if (ok != true || !mounted) return;
    }
    final result = await ref.read(cosmeticActionsProvider.notifier).buy(item);
    if (!mounted) return;
    if (result.ok) {
      unawaited(HapticFeedback.mediumImpact());
      toast.show(
        '${item.name} is yours. Put it on whenever you like.',
        kind: HmToastKind.success,
      );
    } else {
      toast.show(result.message!, kind: HmToastKind.error);
    }
  }

  Future<void> _equip(CosmeticItemView item, {required bool on}) async {
    final toast = HmToast.of(context);
    final result = await ref
        .read(cosmeticActionsProvider.notifier)
        .equip(item.kind, on ? item : null);
    if (!mounted) return;
    if (result.ok) {
      unawaited(HapticFeedback.selectionClick());
      toast.show(
        on ? '${item.name} is on.' : '${item.name} is off.',
        kind: HmToastKind.success,
      );
    } else {
      toast.show(result.message!, kind: HmToastKind.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cosmetics = ref.watch(cosmeticsProvider);
    return HmScreen(
      title: 'Skins and frames',
      onRefresh: () async => ref.refresh(cosmeticsProvider.future),
      body: cosmetics.when(
        loading: () => const HmSkeletonList(label: 'Loading skins and frames'),
        error: (e, _) => HmErrorView(
          message: messageOf(e),
          onRetry: () => ref.invalidate(cosmeticsProvider),
        ),
        data: (cat) => _Body(
          catalogue: cat,
          kind: _kind,
          onKind: (k) => setState(() => _kind = k),
          onBuy: (i) => _buy(i, cat),
          onEquip: _equip,
        ),
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({
    required this.catalogue,
    required this.kind,
    required this.onKind,
    required this.onBuy,
    required this.onEquip,
  });

  final CosmeticCatalogueView catalogue;
  final String? kind;
  final ValueChanged<String?> onKind;
  final ValueChanged<CosmeticItemView> onBuy;
  final void Function(CosmeticItemView item, {required bool on}) onEquip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final busy = ref.watch(cosmeticActionsProvider);
    final me = ref.watch(meProvider).value;
    final shown = [
      for (final i in catalogue.items)
        if (i.kind != 'avatar' && (kind == null || i.kind == kind)) i,
    ];
    return ListView(
      padding: const EdgeInsets.all(HmSpace.lg),
      children: [
        HmBentoGrid(
          children: [
            HmBentoTile(
              span: 2,
              eyebrow: 'Your wallet',
              child: Row(
                children: [
                  Semantics(
                    label: 'Your avatar with the frame you have on',
                    child: HmAvatar(
                      avatarKey: me?.avatarKey,
                      name: me?.nickname ?? '',
                      size: 72,
                      frame: catalogue.equippedFrame?.palette,
                    ),
                  ),
                  const SizedBox(width: HmSpace.lg),
                  Expanded(
                    child: Wrap(
                      spacing: HmSpace.sm,
                      runSpacing: HmSpace.sm,
                      children: [
                        HmTag(
                          key: const Key('cosmetics-points'),
                          label: '${catalogue.points} Points',
                          icon: Icons.stars_rounded,
                        ),
                        HmTag(
                          key: const Key('cosmetics-sparks'),
                          label: '${catalogue.sparks} Sparks',
                          icon: Icons.auto_awesome_rounded,
                        ),
                        HmTag(label: 'Level ${catalogue.level}'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            HmBentoTile(
              span: 2,
              child: Text(
                'Points come from checking in, studying and playing games. '
                'Sparks are bought with money. They only buy looks and never win prizes.',
                style: text.bodyMedium?.copyWith(color: p.textMuted),
              ),
            ),
          ],
        ),
        const SizedBox(height: HmSpace.lg),
        Wrap(
          spacing: HmSpace.sm,
          runSpacing: HmSpace.sm,
          children: [
            _KindChip(
              chipKey: const Key('kind-all'),
              label: 'All',
              selected: kind == null,
              onTap: () => onKind(null),
            ),
            for (final e in cosmeticKindLabels.entries)
              _KindChip(
                chipKey: Key('kind-${e.key}'),
                label: e.value,
                selected: kind == e.key,
                onTap: () => onKind(e.key),
              ),
          ],
        ),
        const SizedBox(height: HmSpace.lg),
        if (shown.isEmpty)
          const HmEmptyView(
            title: 'Nothing here yet',
            message:
                'We have not added any of these. Check back after the next update.',
          )
        else
          HmBentoGrid(
            gap: HmSpace.md,
            children: [
              for (final item in shown)
                HmBentoTile(
                  key: Key('item-${item.key}'),
                  child: _ItemCard(
                    item: item,
                    catalogue: catalogue,
                    myKey: me?.avatarKey,
                    myName: me?.nickname ?? '',
                    busy: busy == item.key,
                    enabled: busy == null,
                    onBuy: () => onBuy(item),
                    onEquip: (on) => onEquip(item, on: on),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

class _KindChip extends StatelessWidget {
  const _KindChip({
    required this.chipKey,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final Key chipKey;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: HmSizes.minTapTarget),
    child: ChoiceChip(
      key: chipKey,
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    ),
  );
}

class _ItemCard extends StatelessWidget {
  const _ItemCard({
    required this.item,
    required this.catalogue,
    required this.myKey,
    required this.myName,
    required this.busy,
    required this.enabled,
    required this.onBuy,
    required this.onEquip,
  });

  final CosmeticItemView item;
  final CosmeticCatalogueView catalogue;
  final String? myKey;
  final String myName;
  final bool busy;
  final bool enabled;
  final VoidCallback onBuy;
  final ValueChanged<bool> onEquip;

  /// What stops the learner from buying right now, in plain words; null when they can.
  String? get _short {
    if (!item.canBuy) return null;
    if (item.paidWithSparks) {
      final need = (item.priceSparks ?? 0) - catalogue.sparks;
      return need > 0
          ? 'You need $need more Sparks. You can get Sparks in the Pro and Sparks screen.'
          : null;
    }
    final need = (item.pricePoints ?? 0) - catalogue.points;
    return need > 0
        ? 'You need $need more Points. Check in daily and study to earn them.'
        : null;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final short = _short;
    final status = item.equipped
        ? 'On'
        : item.owned
        ? 'Yours'
        : (item.lockedReason ?? 'Locked');
    return Semantics(
      container: true,
      label:
          '${item.name}, ${cosmeticKindSingular[item.kind] ?? item.kind}, ${cosmeticRarityLabels[item.rarity] ?? item.rarity}. $status.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: CosmeticPreview(
              item: item,
              avatarKey: myKey,
              name: myName,
              size: 88,
            ),
          ),
          const SizedBox(height: HmSpace.md),
          Text(
            item.name,
            style: text.titleSmall?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: HmSpace.xs),
          Wrap(
            spacing: HmSpace.xs,
            runSpacing: HmSpace.xs,
            children: [
              HmTag(
                label: cosmeticRarityLabels[item.rarity] ?? item.rarity,
                dense: true,
              ),
              HmTag(
                label: cosmeticKindSingular[item.kind] ?? item.kind,
                dense: true,
              ),
            ],
          ),
          if (item.description.isNotEmpty) ...[
            const SizedBox(height: HmSpace.sm),
            Text(
              item.description,
              style: text.bodySmall?.copyWith(color: p.textMuted),
            ),
          ],
          const SizedBox(height: HmSpace.md),
          if (item.owned)
            HmChunkyButton(
              key: Key('equip-${item.key}'),
              label: item.equipped ? 'Take off' : 'Put on',
              tone: item.equipped
                  ? HmButtonTone.secondary
                  : HmButtonTone.primary,
              busy: busy,
              onPressed: enabled ? () => onEquip(!item.equipped) : null,
            )
          else if (item.canBuy)
            HmChunkyButton(
              key: Key('buy-${item.key}'),
              label: item.paidWithSparks
                  ? 'Buy for ${item.priceSparks} Sparks'
                  : 'Buy for ${item.pricePoints} Points',
              busy: busy,
              onPressed: enabled && short == null ? onBuy : null,
            )
          else
            Row(
              children: [
                Icon(Icons.lock_outline_rounded, size: 18, color: p.textMuted),
                const SizedBox(width: HmSpace.xs),
                Expanded(
                  child: Text(
                    item.lockedReason ?? 'Locked',
                    key: Key('locked-${item.key}'),
                    style: text.bodySmall?.copyWith(color: p.textMuted),
                  ),
                ),
              ],
            ),
          if (short != null) ...[
            const SizedBox(height: HmSpace.xs),
            Text(
              short,
              key: Key('short-${item.key}'),
              style: text.bodySmall?.copyWith(color: p.textMuted),
            ),
          ],
        ],
      ),
    );
  }
}

/// A small picture of what the item looks like: a frame around your own avatar, a lamp, a theme swatch or a map strip.
/// Drawn from the item's colours, or its artwork when staff added one.
class CosmeticPreview extends StatelessWidget {
  const CosmeticPreview({
    super.key,
    required this.item,
    this.avatarKey,
    this.name = '',
    this.size = 88,
  });

  final CosmeticItemView item;
  final String? avatarKey;
  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colours = item.palette.length >= 2
        ? item.palette
        : [context.hm.primary, context.hm.gold];
    final art = item.artworkUrl;
    if (art != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(HmRadius.md),
        child: Image.network(
          art,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _drawn(context, colours),
        ),
      );
    }
    return _drawn(context, colours);
  }

  Widget _drawn(BuildContext context, List<Color> colours) {
    switch (item.kind) {
      case 'frame':
        return HmAvatar(
          avatarKey: avatarKey,
          name: name,
          size: size,
          frame: colours,
        );
      case 'skin':
        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(colors: [colours.last, colours.first]),
          ),
          child: Icon(
            Icons.local_fire_department_rounded,
            size: size * 0.5,
            color: Colors.white,
          ),
        );
      case 'theme':
        final dark = colours.first.computeLuminance() < 0.4;
        return Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(HmRadius.md),
            gradient: LinearGradient(
              colors: colours,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Text(
            'Aa',
            style: TextStyle(
              fontSize: size * 0.34,
              fontWeight: FontWeight.w900,
              color: dark ? Colors.white : const Color(0xFF1A1E45),
            ),
          ),
        );
      default:
        return ClipRRect(
          borderRadius: BorderRadius.circular(HmRadius.md),
          child: SizedBox(
            width: size,
            height: size,
            child: Stack(
              children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: colours,
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ),
                for (final (dx, dy) in const [
                  (0.22, 0.62),
                  (0.5, 0.36),
                  (0.76, 0.58),
                ])
                  Positioned(
                    left: size * dx - 6,
                    top: size * dy - 6,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.9),
                        border: Border.all(color: colours.first, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
    }
  }
}

class _SparksConfirm extends StatelessWidget {
  const _SparksConfirm({required this.item, required this.balance});

  final CosmeticItemView item;
  final int balance;

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text('Buy ${item.name}?'),
    content: Text(
      'This uses ${item.priceSparks} of your $balance Sparks. Sparks cannot be '
      'cashed out. The item only changes how things look; it does not change '
      'what you can study.',
    ),
    actions: [
      TextButton(
        key: const Key('sparks-not-now'),
        onPressed: () => Navigator.pop(context, false),
        child: const Text('Not now'),
      ),
      FilledButton(
        key: const Key('sparks-confirm'),
        onPressed: () => Navigator.pop(context, true),
        child: const Text('Buy'),
      ),
    ],
  );
}
