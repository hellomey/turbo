// App blocking during focus sessions (BOLT-0134, ADR 0015). Android only: the native FocusGuardService brings
// HeyMey back when an app outside the allow-list opens. The allow-list stays on this phone.
import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';

typedef InstalledApp = ({String package, String label});

abstract interface class FocusBlocker {
  /// True only in the Android app.
  bool get isSupported;
  Future<bool> hasUsageAccess();
  Future<void> openUsageAccess();
  Future<bool> canDrawOverlays();
  Future<void> openOverlaySettings();
  Future<List<InstalledApp>> installedApps();

  /// Starts blocking until [endsAt]. False when a permission is missing.
  Future<bool> start({
    required List<String> allowed,
    required DateTime endsAt,
    required String subject,
  });
  Future<void> stop();

  /// Labels of apps the guard closed (to say "Back to focus").
  Stream<String> get blocked;
}

class AndroidFocusBlocker implements FocusBlocker {
  AndroidFocusBlocker() {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'blocked') {
        final args = (call.arguments as Map?) ?? const {};
        _blocked.add('${args['label'] ?? args['package'] ?? 'That app'}');
      }
      return null;
    });
  }

  static const _channel = MethodChannel('app.heymey/focus');
  final _blocked = StreamController<String>.broadcast();

  @override
  bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<T?> _call<T>(String m, [Object? args]) async {
    if (!isSupported) return null;
    try {
      return await _channel.invokeMethod<T>(m, args);
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  @override
  Future<bool> hasUsageAccess() async =>
      await _call<bool>('hasUsageAccess') ?? false;

  @override
  Future<void> openUsageAccess() async => _call<bool>('openUsageAccess');

  @override
  Future<bool> canDrawOverlays() async =>
      await _call<bool>('canDrawOverlays') ?? false;

  @override
  Future<void> openOverlaySettings() async =>
      _call<bool>('openOverlaySettings');

  @override
  Future<List<InstalledApp>> installedApps() async {
    final rows = await _call<List<Object?>>('installedApps') ?? const [];
    return [
      for (final r in rows)
        if (r is Map) (package: '${r['package']}', label: '${r['label']}'),
    ];
  }

  @override
  Future<bool> start({
    required List<String> allowed,
    required DateTime endsAt,
    required String subject,
  }) async =>
      await _call<bool>('start', {
        'allowed': allowed,
        'endsAt': endsAt.millisecondsSinceEpoch,
        'subject': subject,
      }) ??
      false;

  @override
  Future<void> stop() async => _call<bool>('stop');

  @override
  Stream<String> get blocked => _blocked.stream;
}

final focusBlockerProvider = Provider<FocusBlocker>(
  (ref) => AndroidFocusBlocker(),
);

/// Packages the user allows during focus, and whether blocking is on. Stored on this phone only.
class FocusPrefs {
  const FocusPrefs({required this.blockApps, required this.allowed});
  final bool blockApps;
  final List<String> allowed;

  static const key = 'hm.focus.prefs';
  static const empty = FocusPrefs(blockApps: false, allowed: []);

  String toJson() => jsonEncode({'blockApps': blockApps, 'allowed': allowed});

  static FocusPrefs fromJson(String? s) {
    if (s == null) return empty;
    try {
      final m = jsonDecode(s) as Map;
      return FocusPrefs(
        blockApps: m['blockApps'] == true,
        allowed: [for (final a in (m['allowed'] as List? ?? const [])) '$a'],
      );
    } on Object {
      return empty;
    }
  }

  FocusPrefs copyWith({bool? blockApps, List<String>? allowed}) => FocusPrefs(
    blockApps: blockApps ?? this.blockApps,
    allowed: allowed ?? this.allowed,
  );
}

class FocusPrefsNotifier extends AsyncNotifier<FocusPrefs> {
  @override
  Future<FocusPrefs> build() async => FocusPrefs.fromJson(
    await ref.read(secureKeyValueProvider).read(FocusPrefs.key),
  );

  Future<void> save(FocusPrefs p) async {
    await ref.read(secureKeyValueProvider).write(FocusPrefs.key, p.toJson());
    state = AsyncData(p);
  }
}

final focusPrefsProvider =
    AsyncNotifierProvider<FocusPrefsNotifier, FocusPrefs>(
      FocusPrefsNotifier.new,
    );
