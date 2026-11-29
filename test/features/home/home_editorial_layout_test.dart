import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/soundify_theme.dart';
import 'package:soundify/core/widgets/soundify_state_view.dart';
import 'package:soundify/features/home/presentation/home_screen.dart';
import 'package:soundify/features/home/presentation/widgets/home_catalog_section.dart';
import 'package:soundify/features/home/presentation/widgets/home_track_lists.dart';
import 'package:soundify/features/tracks/data/models/music_category.dart';
import 'package:soundify/features/tracks/data/models/paginated_tracks.dart';
import 'package:soundify/features/tracks/data/models/track.dart';
import 'package:soundify/features/tracks/providers/tracks_providers.dart';

const _featured = PaginatedTracks(
  results: [Track(id: 'featured', title: 'Featured Song', artist: 'Artist A')],
);
const _latest = PaginatedTracks(
  results: [Track(id: 'latest', title: 'Latest Song', artist: 'Artist B')],
);

Widget _withCatalogs(Widget child) => ProviderScope(
  overrides: [
    featuredTracksProvider.overrideWith((ref) async => _featured),
    latestTracksProvider.overrideWith((ref) async => _latest),
  ],
  child: child,
);

void main() {
  testWidgets('Home section actions open the corresponding catalogs', (
    tester,
  ) async {
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
        GoRoute(
          path: '/catalog/:category',
          builder: (context, state) => Scaffold(
            body: Text('Catalog: ${state.pathParameters['category']}'),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      _withCatalogs(
        MaterialApp.router(routerConfig: router, theme: SoundifyTheme.dark),
      ),
    );
    await tester.pumpAndSettle();

    Finder action(String category) => find.descendant(
      of: find.byKey(ValueKey('home-$category-section')),
      matching: find.text('مشاهده همه'),
    );
    await tester.tap(action('featured'));
    await tester.pumpAndSettle();
    expect(find.text('Catalog: featured'), findsOneWidget);

    router.pop();
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      action('latest'),
      250,
      scrollable: find
          .descendant(
            of: find.byType(CustomScrollView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.tap(action('latest'));
    await tester.pumpAndSettle();
    expect(find.text('Catalog: latest'), findsOneWidget);
  });

  testWidgets('Catalog section renders loading, error, empty and data states', (
    tester,
  ) async {
    var retries = 0;
    Future<void> render(AsyncValue<PaginatedTracks> result) =>
        tester.pumpWidget(
          MaterialApp(
            theme: SoundifyTheme.dark,
            home: Scaffold(
              body: SingleChildScrollView(
                child: HomeCatalogSection(
                  category: MusicCategory.featured,
                  result: result,
                  loading: const HomeFeaturedSkeleton(),
                  emptyMessage: 'Empty catalog',
                  onBrowse: () {},
                  onRetry: () => retries++,
                  dataBuilder: (page) => Text(page.results.first.title!),
                ),
              ),
            ),
          ),
        );

    await render(const AsyncLoading<PaginatedTracks>());
    expect(find.byType(HomeFeaturedSkeleton), findsOneWidget);
    await render(
      AsyncError<PaginatedTracks>(StateError('offline'), StackTrace.empty),
    );
    expect(find.byType(SoundifyErrorState), findsOneWidget);
    await tester.tap(find.text('تلاش مجدد'));
    await tester.pumpAndSettle();
    expect(retries, 1);
    await render(const AsyncData(PaginatedTracks(results: [])));
    expect(find.text('Empty catalog'), findsOneWidget);
    await render(const AsyncData(_featured));
    expect(find.text('Featured Song'), findsOneWidget);
    expect(find.byType(HomeFeaturedSkeleton), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home is scrollable with enlarged text on a narrow RTL window', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      _withCatalogs(
        MaterialApp(
          theme: SoundifyTheme.dark,
          locale: const Locale('fa'),
          supportedLocales: const [Locale('fa')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(2)),
            child: child!,
          ),
          home: const HomeScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('موسیقی برای هر لحظه'), findsOneWidget);
    expect(find.text('Featured Song'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(
      find.text('Latest Song'),
      250,
      scrollable: find
          .descendant(
            of: find.byType(CustomScrollView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Latest Song'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
