import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../auth/session_controller.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/auth/presentation/otp_verification_screen.dart';
import '../../features/auth/presentation/forgot_password_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/auth/presentation/biometric_unlock_screen.dart';
import '../../features/profile/presentation/security_settings_screen.dart';
import '../../features/tracks/presentation/track_details_screen.dart';
import '../../features/search/presentation/search_screen.dart';
import 'startup_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final session = ref.read(sessionControllerProvider);

  final router = GoRouter(
    initialLocation: '/startup',
    refreshListenable: session,

    redirect: (context, state) {
      final location = state.matchedLocation;

      final isStartup = location == '/startup';
      final isUnlock = location == '/unlock';

      final isAuthPage =
          location == '/login' ||
          location == '/register' ||
          location == '/verify-otp' ||
          location == '/forgot-password';

      if (session.status == SessionStatus.loading) {
        return isStartup ? null : '/startup';
      }

      if (session.status == SessionStatus.unauthenticated) {
        return isAuthPage ? null : '/login';
      }

      if (session.status == SessionStatus.locked) {
        return isUnlock ? null : '/unlock';
      }

      if (isStartup || isUnlock || isAuthPage) {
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

      GoRoute(
        path: '/verify-otp',
        builder: (context, state) {
          final email = state.uri.queryParameters['email'] ?? '';

          final initialCodeSent =
              state.uri.queryParameters['initial_sent'] == '1';

          return OtpVerificationScreen(
            email: email,
            initialCodeSent: initialCodeSent,
          );
        },
      ),

      GoRoute(
        path: '/forgot-password',
        builder: (context, state) {
          return const ForgotPasswordScreen();
        },
      ),

      GoRoute(
        path: '/unlock',
        builder: (context, state) => const BiometricUnlockScreen(),
      ),

      GoRoute(
        path: '/security',
        builder: (context, state) => const SecuritySettingsScreen(),
      ),

      GoRoute(
        path: '/tracks/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;

          return TrackDetailsScreen(id: id);
        },
      ),

      GoRoute(
        path: '/search',
        builder: (context, state) => const SearchScreen(),
      ),
    ],
  );

  ref.onDispose(router.dispose);

  return router;
});
