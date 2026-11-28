import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/auth/session_cleanup.dart';
import 'core/router/app_router.dart';

class SoundifyApp extends ConsumerWidget {
  const SoundifyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(sessionCleanupProvider);
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'Soundify',
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      locale: const Locale('fa'),
      supportedLocales: const [Locale('fa')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
    );
  }
}
