import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';

import 'src/router.dart';
import 'src/shell.dart';

/// Keep in step with `version:` in pubspec.yaml (compared with X-Min-App-Version, §37).
const appVersion = '0.1.0';

/// HeyMey mobile app. Composition root only: screens come from hm_features. Never depends on hm_desk.
void main() {
  runApp(
    ProviderScope(
      // Errors are shown with a "Try again" button instead of silent retries.
      retry: (_, _) => null,
      overrides: [
        apiConfigProvider.overrideWithValue(
          ApiConfig.fromEnvironment(appVersion: appVersion),
        ),
        // Features open routes through the app router (release 2.3), so a step picked in a sheet still
        // opens after the screen under it has closed.
        routeOpenerProvider.overrideWith(
          (ref) =>
              (_, route) => ref.read(routerProvider).push(route),
        ),
        goTodayProvider.overrideWith(
          (ref) =>
              (_) => ref.read(routerProvider).go('/today'),
        ),
        liteModeProvider.overrideWith(
          (ref) => ref.watch(sessionProvider) == SessionStatus.signedIn
              ? (ref.watch(meProvider).value?.liteMode ?? false)
              : false,
        ),
      ],
      child: const HeyMeyApp(),
    ),
  );
}

class HeyMeyApp extends ConsumerWidget {
  const HeyMeyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final updateRequired = ref.watch(updateRequiredProvider);
    return MaterialApp.router(
      title: 'HeyMey',
      theme: HmTheme.light(),
      darkTheme: HmTheme.dark(),
      // Warm light by default (BOLT-0117); the learner can pick dark or "follow the phone" in Settings.
      themeMode: ref.watch(themeModeProvider),
      routerConfig: ref.watch(routerProvider),
      // Calm Mode (§10.7) and Lite Mode (§10.8) switch off celebrations and decorative motion.
      builder: (context, child) => HmModes(
        calm: ref.watch(meProvider).value?.calmMode ?? false,
        lite: ref.watch(liteModeProvider),
        child: HmToaster(
          child: updateRequired
              ? const UpdateRequiredView()
              : UpdateGate(navigatorKey: rootNavigatorKey, child: child!),
        ),
      ),
    );
  }
}
