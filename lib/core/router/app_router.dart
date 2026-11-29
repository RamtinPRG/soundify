import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../auth/session_controller.dart';

// Authentication
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/auth/presentation/otp_verification_screen.dart';
import '../../features/auth/presentation/forgot_password_screen.dart';
import '../../features/auth/presentation/biometric_unlock_screen.dart';

// Main pages
import '../../features/home/presentation/home_screen.dart';
import '../../features/search/presentation/search_screen.dart';
import '../../features/library/presentation/library_screen.dart';

// Other pages
import '../../features/tracks/presentation/track_details_screen.dart';
import '../../features/profile/presentation/security_settings_screen.dart';

// Router widgets
import 'main_shell_screen.dart';
import 'startup_screen.dart';
import 'soundify_page_transitions.dart';
import 'soundify_player_page.dart';
import 'widgets/soundify_branch_container.dart';

import '../../features/playlists/presentation/playlist_details_screen.dart';

import '../../features/player/presentation/now_playing_screen.dart';

import '../../features/onboarding/providers/onboarding_controller.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';

import '../../features/profile/presentation/profile_screen.dart';

import 'package:soundify/features/tracks/data/models/music_category.dart';
import 'package:soundify/features/tracks/presentation/category_tracks_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final session = ref.read(sessionControllerProvider);
  final onboarding = ref.watch(onboardingControllerProvider);

  final router = GoRouter(
    initialLocation: '/startup',
    refreshListenable: Listenable.merge([session, onboarding]),

    redirect: (context, state) {
      final location = state.matchedLocation;

      final isStartup = location == '/startup';
      final isUnlock = location == '/unlock';

      final isAuthPage =
          location == '/login' ||
          location == '/register' ||
          location == '/verify-otp' ||
          location == '/forgot-password';

      if (onboarding.status == OnboardingStatus.loading) {
        return state.matchedLocation == '/startup' ? null : '/startup';
      }

      if (onboarding.status == OnboardingStatus.required) {
        return state.matchedLocation == '/onboarding' ? null : '/onboarding';
      }

      // Onboarding has just finished.
      // Let the existing session logic choose the next screen.
      if (state.matchedLocation == '/onboarding') {
        return '/startup';
      }

      if (session.status == SessionStatus.loading) {
        return isStartup ? null : '/startup';
      }

      if (session.status == SessionStatus.unauthenticated) {
        return isAuthPage ? null : '/login';
      }

      if (session.status == SessionStatus.locked) {
        return isUnlock ? null : '/unlock';
      }

      // Authenticated users go directly to Home
      // when visiting authentication-only routes.
      if (isStartup || isUnlock || isAuthPage) {
        return '/home';
      }

      return null;
    },

    routes: [
      // Startup
      GoRoute(
        path: '/startup',
        builder: (context, state) => const StartupScreen(),
      ),

      // Authentication routes
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),

      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),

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
        builder: (context, state) => const ForgotPasswordScreen(),
      ),

      GoRoute(
        path: '/unlock',
        builder: (context, state) => const BiometricUnlockScreen(),
      ),

      // Main navigation tabs
      StatefulShellRoute(
        navigatorContainerBuilder: (context, navigationShell, children) {
          return SoundifyBranchContainer(
            currentIndex: navigationShell.currentIndex,
            children: children,
          );
        },
        builder: (context, state, navigationShell) {
          return MainShellScreen(navigationShell: navigationShell);
        },
        branches: [
          // Home tab
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),

          // Search tab
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/search',
                builder: (context, state) => const SearchScreen(),
              ),
            ],
          ),

          // Library tab
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/library',
                builder: (context, state) => const LibraryScreen(),
              ),
            ],
          ),
        ],
      ),

      // Track details
      GoRoute(
        path: '/tracks/:id',
        pageBuilder: (context, state) {
          final id = state.pathParameters['id']!;

          return soundifyDetailPage(context, state, TrackDetailsScreen(id: id));
        },
      ),

      // Security settings
      GoRoute(
        path: '/security',
        pageBuilder: (context, state) =>
            soundifyDetailPage(context, state, const SecuritySettingsScreen()),
      ),

      GoRoute(
        path: '/playlists/:id',
        pageBuilder: (context, state) {
          final rawId = state.pathParameters['id'];
          final id = int.tryParse(rawId ?? '');

          if (id == null || id <= 0) {
            return soundifyDetailPage(
              context,
              state,
              const Scaffold(
                body: Center(child: Text('شناسه پلی‌لیست نامعتبر است')),
              ),
            );
          }

          return soundifyDetailPage(
            context,
            state,
            PlaylistDetailsScreen(playlistId: id),
          );
        },
      ),

      GoRoute(
        path: '/now-playing',
        pageBuilder: (context, state) =>
            soundifyPlayerPage(context, state, const NowPlayingScreen()),
      ),

      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),

      GoRoute(
        path: '/profile',
        pageBuilder: (context, state) =>
            soundifyDetailPage(context, state, const ProfileScreen()),
      ),

      GoRoute(
        path: '/catalog/:category',
        pageBuilder: (context, state) {
          final category = MusicCategory.fromSlug(
            state.pathParameters['category'],
          );

          if (category == null) {
            return soundifyDetailPage(
              context,
              state,
              Scaffold(
                appBar: AppBar(),
                body: const Center(child: Text('دسته‌بندی موردنظر یافت نشد')),
              ),
            );
          }

          return soundifyDetailPage(
            context,
            state,
            CategoryTracksScreen(key: ValueKey(category), category: category),
          );
        },
      ),
    ],
  );

  ref.onDispose(router.dispose);

  return router;
});
