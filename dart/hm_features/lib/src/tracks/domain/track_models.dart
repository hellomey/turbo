import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

/// The six catalogue groups (plan v2 §2), in display order.
enum TrackCategory {
  government('government', 'Government jobs', Icons.account_balance_rounded),
  entrance('entrance', 'Entrance exams', Icons.school_rounded),
  university('university', 'College and university', Icons.apartment_rounded),
  professional(
    'professional',
    'Professional courses',
    Icons.work_outline_rounded,
  ),
  school('school', 'School', Icons.backpack_outlined),
  others('others', 'Study abroad and skills', Icons.public_rounded);

  const TrackCategory(this.wire, this.label, this.icon);
  final String wire;
  final String label;
  final IconData icon;

  static TrackCategory of(String? wire) =>
      values.firstWhere((c) => c.wire == wire, orElse: () => government);
}

@immutable
class TrackView {
  const TrackView({
    required this.code,
    required this.name,
    required this.conductingBody,
    required this.category,
    required this.live,
    required this.forMinors,
  });

  final String code;
  final String name;
  final String conductingBody;
  final TrackCategory category;

  /// Full lessons, past papers and mocks are ready. Other exams start with the syllabus map and practice while
  /// lessons are written; the app says so plainly.
  final bool live;

  /// Mostly learners under 18 (school, JEE, NEET). Accounts are 18+ for now; under-18s join through a guardian
  /// later (DPDP).
  final bool forMinors;

  static TrackView fromJson(Map<String, dynamic> j) => TrackView(
    code: '${j['code']}',
    name: '${j['name']}',
    conductingBody: '${j['conductingBody'] ?? ''}',
    category: TrackCategory.of(j['category'] as String?),
    live: j['fullPrep'] == true,
    forMinors: j['audience'] == 'minor',
  );
}

/// The picture on an exam card.
HmPic trackPic(TrackView t) => switch (t.category) {
  TrackCategory.government =>
    t.code.contains('group-1')
        ? HmPic.icGroup1
        : t.code.contains('group-2')
        ? HmPic.icGroup2
        : HmPic.icGroup4,
  TrackCategory.entrance => HmPic.icPencilMath,
  TrackCategory.university => HmPic.icAptitude,
  TrackCategory.professional => HmPic.icEconomy,
  TrackCategory.school => HmPic.meyPencil,
  TrackCategory.others => HmPic.icGeography,
};
