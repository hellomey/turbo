import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';

import '../domain/track_models.dart';

/// Every exam HeyMey covers (plan v2 §2), from the public catalogue.
final tracksProvider = FutureProvider<List<TrackView>>((ref) async {
  final items = await ref.watch(hmApiProvider).listExams();
  return [for (final j in items) TrackView.fromJson(j)];
});
