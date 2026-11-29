import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/auth/session_cleanup.dart';
import 'core/design_system/soundify_theme.dart';
import 'core/router/app_router.dart';
import 'core/preferences/application_preferences.dart';
import 'core/preferences/preference_frame.dart';
import 'core/widgets/soundify_system_frame.dart';

class SoundifyApp extends ConsumerWidget {
  const SoundifyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(sessionCleanupProvider);
    final router = ref.watch(appRouterProvider);
    final preferences = ref.watch(applicationPreferencesProvider);

    return MaterialApp.router(
      title: 'Soundify',
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      locale: const Locale('fa'),
      supportedLocales: const [Locale('fa')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: SoundifyTheme.dark,
      builder: (context, child) => SoundifyPreferenceFrame(
        preferences: preferences,
        child: SoundifySystemFrame(child: child ?? const SizedBox.shrink()),
      ),
    );
  }
}
