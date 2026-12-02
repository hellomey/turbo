import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:material_ui/material_ui.dart';

import '../common/ports.dart';

/// The app's Google Play listing. The Play build sends people here when Play's own update screen is unavailable.
const playListingUrl =
    'https://play.google.com/store/apps/details?id=app.heymey.heymey_mobile';

/// How "Update now" installs the new version. Sideload: open the APK link the server gives. Play build: Google
/// Play's own update screen (Play In-App Updates); the Play build never downloads an APK itself (Play policy).
final updateInstallerProvider = Provider<Future<void> Function(AppUpdate)>((
  ref,
) {
  final opener = ref.watch(linkOpenerProvider);
  if (ref.watch(distributionProvider) == Distribution.sideload) {
    return (u) => opener.open(u.downloadUrl);
  }
  return (_) async {
    try {
      final info = await InAppUpdate.checkForUpdate();
      if (info.updateAvailability == UpdateAvailability.updateAvailable &&
          info.immediateUpdateAllowed) {
        await InAppUpdate.performImmediateUpdate();
        return;
      }
    } on Object {
      // Not installed by Play (internal app sharing, a test device): the listing still has the update.
    }
    await opener.open(playListingUrl);
  };
});

/// In-app update (release 2.1, item 11). The sideload APK is installed from heymey.app, so it gets no store
/// updates: on start the app asks the server for the latest version and offers it. The Play build asks the same
/// server, then lets Google Play install it ([updateInstallerProvider]).
enum UpdateLevel { none, soft, hard }

@immutable
class AppUpdate {
  const AppUpdate({
    required this.level,
    required this.current,
    required this.latest,
    required this.notes,
    required this.downloadUrl,
  });

  static const none = AppUpdate(
    level: UpdateLevel.none,
    current: '',
    latest: '',
    notes: '',
    downloadUrl: '',
  );

  final UpdateLevel level;
  final String current;
  final String latest;
  final String notes;
  final String downloadUrl;

  /// Pure decision, tested without a server: below the minimum is a hard update, below the latest a soft one.
  static AppUpdate decide({
    required String current,
    required Map<String, dynamic> server,
  }) {
    final latest = '${server['latestVersion'] ?? '0.0.0'}';
    final min = '${server['minVersion'] ?? '0.0.0'}';
    final level = isVersionLower(current, min)
        ? UpdateLevel.hard
        : isVersionLower(current, latest)
        ? UpdateLevel.soft
        : UpdateLevel.none;
    return AppUpdate(
      level: level,
      current: current,
      latest: latest,
      notes: '${server['releaseNotes'] ?? ''}'.trim(),
      downloadUrl: '${server['downloadUrl'] ?? ''}',
    );
  }
}

/// True only on the Android app. Web and iOS never show the prompt.
final updatesSupportedProvider = Provider<bool>(
  (ref) => !kIsWeb && defaultTargetPlatform == TargetPlatform.android,
);

/// The check. Any failure (offline, slow, old server) means "no prompt": an update check never blocks study.
final appUpdateProvider = FutureProvider<AppUpdate>((ref) async {
  if (!ref.watch(updatesSupportedProvider)) return AppUpdate.none;
  final current = ref.watch(apiConfigProvider).appVersion;
  try {
    final server = await ref.watch(hmApiProvider).appVersion();
    return AppUpdate.decide(current: current, server: server);
  } on Object {
    return AppUpdate.none;
  }
});

/// "Remind me later" hides a soft update for 3 days, per version, on this phone.
class UpdateSnooze {
  UpdateSnooze(this._kv, this._now);

  static const key = 'hm.update.snooze';
  static const period = Duration(days: 3);

  final SecureKeyValue _kv;
  final DateTime Function() _now;

  Future<bool> isSnoozed(String version) async {
    final raw = await _kv.read(key);
    if (raw == null) return false;
    final parts = raw.split('|');
    if (parts.length != 2 || parts[0] != version) return false;
    final at = DateTime.tryParse(parts[1]);
    return at != null && _now().difference(at) < period;
  }

  Future<void> snooze(String version) =>
      _kv.write(key, '$version|${_now().toIso8601String()}');
}

final updateSnoozeProvider = Provider<UpdateSnooze>(
  (ref) =>
      UpdateSnooze(ref.watch(secureKeyValueProvider), ref.watch(clockProvider)),
);

/// Wrap the app's routes with this. A hard update replaces the app with [UpdateRequiredScreen]; a soft update
/// opens [UpdateDialog] once, unless the learner chose "Remind me later" in the last 3 days.
class UpdateGate extends ConsumerStatefulWidget {
  const UpdateGate({super.key, required this.child, this.navigatorKey});

  final Widget child;

  /// The router's navigator, so the dialog can open above the routes.
  final GlobalKey<NavigatorState>? navigatorKey;

  @override
  ConsumerState<UpdateGate> createState() => _UpdateGateState();
}

class _UpdateGateState extends ConsumerState<UpdateGate> {
  bool _offered = false;

  Future<void> _offer(AppUpdate u) async {
    _offered = true;
    final snooze = ref.read(updateSnoozeProvider);
    if (await snooze.isSnoozed(u.latest)) return;
    final nav = widget.navigatorKey?.currentState;
    final ctx = nav?.context ?? (mounted ? context : null);
    if (ctx == null || !ctx.mounted) return;
    final choice = await showDialog<bool>(
      context: ctx,
      builder: (_) => UpdateDialog(update: u),
    );
    if (choice != true) await snooze.snooze(u.latest);
  }

  @override
  Widget build(BuildContext context) {
    final u = ref.watch(appUpdateProvider).value ?? AppUpdate.none;
    if (u.level == UpdateLevel.hard) {
      return UpdateRequiredScreen(update: u);
    }
    if (u.level == UpdateLevel.soft && !_offered) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_offered) unawaited(_offer(u));
      });
    }
    return widget.child;
  }
}

String _notes(AppUpdate u) =>
    u.notes.isEmpty ? 'Fixes and small improvements.' : u.notes;

/// Soft update: Mey, what changed, "Update now" and "Remind me later".
class UpdateDialog extends ConsumerWidget {
  const UpdateDialog({super.key, required this.update});

  final AppUpdate update;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    return Dialog(
      key: const Key('update-dialog'),
      insetPadding: const EdgeInsets.all(HmSpace.lg),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(HmSpace.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(child: HmMey(HmPic.meyHoldLamp, size: 96)),
              const SizedBox(height: HmSpace.md),
              Semantics(
                header: true,
                child: Text(
                  'HeyMey ${update.latest} is ready',
                  textAlign: TextAlign.center,
                  style: text.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                ),
              ),
              const SizedBox(height: HmSpace.xs),
              Text(
                'You have ${update.current}. Your progress stays as it is.',
                textAlign: TextAlign.center,
                style: text.bodyMedium?.copyWith(color: p.textMuted),
              ),
              const SizedBox(height: HmSpace.lg),
              Container(
                padding: const EdgeInsets.all(HmSpace.md),
                decoration: BoxDecoration(
                  color: p.surface2,
                  borderRadius: BorderRadius.circular(HmRadius.md),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'What changed',
                      style: text.labelLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: HmSpace.xs),
                    Text(_notes(update), style: text.bodyMedium),
                  ],
                ),
              ),
              const SizedBox(height: HmSpace.lg),
              HmPrimaryButton(
                key: const Key('update-now'),
                label: 'Update now',
                onPressed: () {
                  unawaited(ref.read(updateInstallerProvider)(update));
                  Navigator.of(context).pop(true);
                },
              ),
              const SizedBox(height: HmSpace.sm),
              HmSecondaryButton(
                key: const Key('update-later'),
                label: 'Remind me later',
                onPressed: () => Navigator.of(context).pop(false),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Hard update: this version is too old to talk to the server safely. Nothing else on screen.
class UpdateRequiredScreen extends ConsumerWidget {
  const UpdateRequiredScreen({super.key, required this.update});

  final AppUpdate update;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final play = ref.watch(distributionProvider) == Distribution.play;
    return Scaffold(
      key: const Key('update-required'),
      backgroundColor: p.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(HmSpace.xl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(child: HmMey(HmPic.meyPencil, size: 140)),
                  const SizedBox(height: HmSpace.lg),
                  Semantics(
                    header: true,
                    child: Text(
                      'Update HeyMey to keep studying',
                      textAlign: TextAlign.center,
                      style: text.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const SizedBox(height: HmSpace.sm),
                  Text(
                    'This version (${update.current}) no longer works with our server. '
                    'Install ${update.latest} from ${play ? 'Google Play' : 'heymey.app'}. Your lamps, plan '
                    'and progress are saved on your account and will be there after the update.',
                    textAlign: TextAlign.center,
                    style: text.bodyLarge,
                  ),
                  const SizedBox(height: HmSpace.lg),
                  Text(
                    _notes(update),
                    textAlign: TextAlign.center,
                    style: text.bodyMedium?.copyWith(color: p.textMuted),
                  ),
                  const SizedBox(height: HmSpace.xl),
                  HmPrimaryButton(
                    key: const Key('update-required-now'),
                    label: play
                        ? 'Update on Google Play'
                        : 'Download the update',
                    onPressed: () => ref.read(updateInstallerProvider)(update),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
