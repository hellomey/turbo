import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../tokens.dart';
import 'dicebear_thumbs.dart';

/// Bundled avatars: DiceBear "Lorelei" by Lisa Wischofsky, CC0 1.0. Fetched once with fixed seeds and shipped in
/// the app, so nothing about the user is sent to DiceBear.
abstract final class HmAvatars {
  static const count = 12;

  static String asset(int id) => 'packages/hm_design/assets/avatars/a$id.svg';

  static bool valid(int? id) => id != null && id >= 1 && id <= count;
}

/// A round avatar. Order of preference: the learner's DiceBear seed (drawn on the device), the old numbered
/// picture, then the name's first letter on amber.
class HmAvatar extends StatelessWidget {
  const HmAvatar({
    super.key,
    this.id,
    this.seed,
    this.style,
    this.name = '',
    this.size = 64,
    this.ring = true,
  });

  final int? id;

  /// DiceBear seed stored on the account. Wins over [id] when set.
  final String? seed;

  /// DiceBear colour set (see [DiceBearThumbs.styles]); null means the default.
  final String? style;
  final String name;

  static final _cache = <String, String>{};

  static String _svg(String seed, String? style) {
    final key = '${style ?? ''}|$seed';
    if (_cache.length > 200) _cache.clear();
    return _cache.putIfAbsent(
      key,
      () =>
          DiceBearThumbs.svg(seed, style: style ?? DiceBearThumbs.defaultStyle),
    );
  }

  final double size;
  final bool ring;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final s = seed;
    final inner = (s != null && s.isNotEmpty)
        ? ClipOval(
            child: SvgPicture.string(_svg(s, style), width: size, height: size),
          )
        : HmAvatars.valid(id)
        ? ClipOval(
            child: SvgPicture.asset(
              HmAvatars.asset(id!),
              width: size,
              height: size,
            ),
          )
        : Container(
            width: size,
            height: size,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFFFFEFD5),
            ),
            child: Text(
              name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase(),
              style: TextStyle(
                fontSize: size * 0.42,
                fontWeight: FontWeight.w900,
                color: p.primaryText,
              ),
            ),
          );
    if (!ring) return ExcludeSemantics(child: inner);
    return ExcludeSemantics(
      child: Container(
        padding: EdgeInsets.all(size * 0.05),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: SweepGradient(
            colors: [p.primary, const Color(0xFFFFD36E), p.primary],
          ),
        ),
        child: Container(
          padding: EdgeInsets.all(size * 0.03),
          decoration: BoxDecoration(shape: BoxShape.circle, color: p.surface),
          child: inner,
        ),
      ),
    );
  }
}
