import 'package:flutter/painting.dart' show Color;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';

import '../../common/ports.dart';
import '../domain/cosmetic_models.dart';
import 'store_controller.dart';

/// The catalogue with what I own and have on. Cached for the session; changed by buying or putting something on.
/// Avatars that Desk added without a new app release get their artwork link registered here, so [HmAvatar] can draw them.
final cosmeticsProvider = FutureProvider<CosmeticCatalogueView>((ref) async {
  final json = await ref.watch(hmApiProvider).cosmetics();
  final view = CosmeticCatalogueView.fromJson(json);
  HmAvatars.registerRemote({
    for (final i in view.ofKind('avatar'))
      if (i.artworkUrl != null && !HmAvatars.valid(i.key)) i.key: i.artworkUrl!,
  });
  return view;
});

/// Colours of the frame I have on, for [HmAvatar.frame]. Null until the catalogue loads (or offline): the plain ring.
final myFrameColoursProvider = Provider<List<Color>?>((ref) {
  final colours = ref.watch(cosmeticsProvider).value?.equippedFrame?.palette;
  return colours != null && colours.length >= 2 ? colours : null;
});

/// The theme I have on: its first palette colour tints the page ([HmPalette.tinted]). Null for none or offline.
final myThemeTintProvider = Provider<Color?>((ref) {
  final c = ref.watch(cosmeticsProvider).value?.equippedOf('theme')?.palette;
  return c == null || c.isEmpty ? null : c.first;
});

/// The map skin I have on: its colours wash the Study Map background. Null for none or offline.
final myMapSkinColoursProvider = Provider<List<Color>?>((ref) {
  final c = ref.watch(cosmeticsProvider).value?.equippedOf('map_skin')?.palette;
  return c == null || c.isEmpty ? null : c;
});

/// What happened to a buy or equip. A null [message] means it worked.
class CosmeticResult {
  const CosmeticResult.ok() : message = null;
  const CosmeticResult.failed(String this.message);
  final String? message;
  bool get ok => message == null;
}

/// One store action at a time. State is the key being worked on, or null.
class CosmeticActions extends Notifier<String?> {
  @override
  String? build() => null;

  Future<CosmeticResult> buy(CosmeticItemView item) async {
    if (state != null) return const CosmeticResult.ok();
    state = item.key;
    try {
      await ref.read(hmApiProvider).buyCosmetic(item.key);
      ref.invalidate(cosmeticsProvider);
      // Sparks balance lives with the subscription view.
      if (item.paidWithSparks) ref.invalidate(subscriptionProvider);
      return const CosmeticResult.ok();
    } on Object catch (e) {
      return CosmeticResult.failed(messageOf(e));
    } finally {
      state = null;
    }
  }

  /// [item] null takes the item of [kind] off.
  Future<CosmeticResult> equip(String kind, CosmeticItemView? item) async {
    if (state != null) return const CosmeticResult.ok();
    state = item?.key ?? kind;
    try {
      await ref.read(hmApiProvider).equipCosmetic(kind, item?.key);
      ref.invalidate(cosmeticsProvider);
      return const CosmeticResult.ok();
    } on Object catch (e) {
      return CosmeticResult.failed(messageOf(e));
    } finally {
      state = null;
    }
  }
}

final cosmeticActionsProvider = NotifierProvider<CosmeticActions, String?>(
  CosmeticActions.new,
);
