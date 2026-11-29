import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/soundify_theme.dart';
import 'package:soundify/core/widgets/soundify_app_bar.dart';
import 'package:soundify/features/home/presentation/home_screen.dart';
import 'package:soundify/features/tracks/data/models/paginated_tracks.dart';
import 'package:soundify/features/tracks/providers/tracks_providers.dart';

void main() {
  testWidgets('Home header opens profile and removes duplicate actions', (
    tester,
  ) async {
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
        GoRoute(
          path: '/profile',
          builder: (context, state) => const Scaffold(body: Text('Profile')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          featuredTracksProvider.overrideWith(
            (ref) async => const PaginatedTracks(results: []),
          ),
          latestTracksProvider.overrideWith(
            (ref) async => const PaginatedTracks(results: []),
          ),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          theme: SoundifyTheme.dark,
        ),
      ),
    );
    await tester.pumpAndSettle();
    final header = find.byType(SoundifyAppBar);
    expect(header, findsOneWidget);
    expect(find.byTooltip('تنظیمات امنیتی'), findsNothing);
    expect(find.byTooltip('خروج از حساب'), findsNothing);
    await tester.tap(find.byTooltip('پروفایل کاربری'));
    await tester.pumpAndSettle();
    expect(find.text('Profile'), findsOneWidget);
  });
}
