import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../auth/session_controller.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import 'startup_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final session = ref.read(sessionControllerProvider);

  final router = GoRouter(
    initialLocation: '/startup',
    refreshListenable: session,

    redirect: (context, state) {
      final location = state.matchedLocation;

      final isStartup = location == '/startup';
      final isAuthPage = location == '/login' || location == '/register';

      if (session.status == SessionStatus.loading) {
        return isStartup ? null : '/startup';
      }

      if (session.status == SessionStatus.unauthenticated) {
        return isAuthPage ? null : '/login';
      }

      if (isStartup || isAuthPage) {
        return '/home';
      }

      return null;
    },

    routes: [
      GoRoute(
        path: '/startup',
        builder: (context, state) => const StartupScreen(),
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(path: '/home', builder: (context, state) => const HomeScreen()),
    ],
  );

  ref.onDispose(router.dispose);

  return router;
});
