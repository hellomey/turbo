import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../profile/application/profile_controller.dart';
import '../../stats/study_stats_screen.dart';

/// The learner's own numbers on the Pro screen (release 2.1, item 12). Each one is null when it could not load,
/// so the screen shows what it has and never a made-up figure.
@immutable
class ProProgress {
  const ProProgress({
    this.lampsLit,
    this.lampsTotal,
    this.focusSecondsThisMonth,
    this.studyDaysThisMonth,
    this.mocksDone,
    this.accountDays,
  });

  final int? lampsLit;
  final int? lampsTotal;
  final int? focusSecondsThisMonth;
  final int? studyDaysThisMonth;
  final int? mocksDone;

  /// Days since the account was made.
  final int? accountDays;

  /// New learners are told to use the free plan steadily first: an account under 14 days old, or one with
  /// little study so far (under 3 lamps and under 5 study days this month).
  bool get isNew {
    final days = accountDays;
    if (days != null && days < 14) return true;
    final lit = lampsLit;
    final studyDays = studyDaysThisMonth;
    if (lit == null || studyDays == null) return false;
    return lit < 3 && studyDays < 5;
  }
}

Future<T?> _orNull<T>(Future<T> f) async {
  try {
    return await f;
  } on Object {
    return null;
  }
}

final proProgressProvider = FutureProvider.autoDispose<ProProgress>((
  ref,
) async {
  final now = DateTime.now();
  final (me, lamps, focus, mocks) = await (
    _orNull(ref.watch(meProvider.future)),
    _orNull(ref.watch(lampCountsProvider.future)),
    _orNull(ref.watch(focusTimeStatsProvider.future)),
    _orNull(ref.watch(mockTrendStatsProvider.future)),
  ).wait;
  final created = me?.createdAt;
  return ProProgress(
    lampsLit: lamps?.lit,
    lampsTotal: lamps?.total,
    focusSecondsThisMonth: focus?.monthDays.fold<int>(
      0,
      (sum, d) => sum + d.seconds,
    ),
    studyDaysThisMonth: focus?.monthStudyDays,
    mocksDone: mocks?.scores.length,
    accountDays: created == null ? null : now.difference(created).inDays,
  );
});
