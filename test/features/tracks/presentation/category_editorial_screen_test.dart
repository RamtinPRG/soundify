import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/colors.dart';
import 'package:soundify/core/design_system/soundify_theme.dart';
import 'package:soundify/core/widgets/soundify_pagination.dart';
import 'package:soundify/core/widgets/soundify_skeleton.dart';
import 'package:soundify/core/widgets/soundify_state_view.dart';
import 'package:soundify/features/player/data/playback_controller.dart';
import 'package:soundify/features/tracks/data/models/music_category.dart';
import 'package:soundify/features/tracks/data/models/paginated_tracks.dart';
import 'package:soundify/features/tracks/data/models/track.dart';
import 'package:soundify/features/tracks/presentation/category_tracks_screen.dart';
import 'package:soundify/features/tracks/presentation/widgets/music_category_header.dart';
import 'package:soundify/features/tracks/presentation/widgets/soundify_track_tile.dart';
import 'package:soundify/features/tracks/providers/category_tracks_provider.dart';

import '../../../support/test_playback_controller.dart';

const _firstPage = PaginatedTracks(
  count: 2,
  next: 'https://example.com?page=2',
  results: [Track(id: 'first', title: 'First track')],
);

Widget _host({
  required TestPlaybackController playback,
  required Future<PaginatedTracks> Function(CategoryRequest) load,
  double scale = 1,
}) => ProviderScope(
  retry: (retryCount, error) => null,
  overrides: [
    playbackControllerProvider.overrideWithValue(playback),
    categoryTracksProvider.overrideWith((ref, request) => load(request)),
  ],
  child: MaterialApp(
    theme: SoundifyTheme.dark,
    locale: const Locale('fa'),
    supportedLocales: const [Locale('fa')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(scale)),
      child: child!,
    ),
    home: const CategoryTracksScreen(category: MusicCategory.latest),
  ),
);

void main() {
  testWidgets('Collection headers use category colors and server counts', (
    tester,
  ) async {
    const palettes = [
      SoundifyColors.featured,
      SoundifyColors.latest,
      SoundifyColors.shortest,
      SoundifyColors.longest,
      SoundifyColors.allTracks,
    ];
    for (final category in MusicCategory.values) {
      await tester.pumpWidget(
        MaterialApp(
          theme: SoundifyTheme.dark,
          home: Scaffold(
            body: MusicCategoryHeader(
              category: category,
              page: 1,
              totalCount: 25,
            ),
          ),
        ),
      );
      final decoration =
          tester
                  .widget<DecoratedBox>(
                    find
                        .descendant(
                          of: find.byType(MusicCategoryHeader),
                          matching: find.byType(DecoratedBox),
                        )
                        .first,
                  )
                  .decoration
              as BoxDecoration;
      expect(decoration.color, palettes[category.index]);
      expect(find.text('۲۵ آهنگ در این مجموعه'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Header persists from loading to data with no reported count', (
    tester,
  ) async {
    final playback = TestPlaybackController();
    addTearDown(playback.dispose);
    final pending = Completer<PaginatedTracks>();
    await tester.pumpWidget(
      _host(playback: playback, load: (_) => pending.future),
    );
    await tester.pump();
    expect(find.byType(MusicCategoryHeader), findsOneWidget);
    expect(find.byType(SoundifyTrackListSkeleton), findsOneWidget);
    expect(find.text('صفحه جاری: ۱'), findsOneWidget);
    pending.complete(
      const PaginatedTracks(
        results: [Track(id: 'one', title: 'Loaded track')],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(MusicCategoryHeader), findsOneWidget);
    expect(find.byType(SoundifyTrackListSkeleton), findsNothing);
    expect(find.byType(SoundifyTrackTile), findsOneWidget);
    expect(find.text('Loaded track'), findsOneWidget);
    expect(find.text('صفحه جاری: ۱'), findsOneWidget);
  });

  testWidgets('Failed later page can retry or return to the previous page', (
    tester,
  ) async {
    final playback = TestPlaybackController();
    addTearDown(playback.dispose);
    var attempts = 0;
    await tester.pumpWidget(
      _host(
        playback: playback,
        load: (request) async {
          if (request.page == 1) return _firstPage;
          attempts++;
          throw StateError('offline');
        },
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('صفحه بعد'));
    await tester.pumpAndSettle();
    expect(find.byType(MusicCategoryHeader), findsOneWidget);
    expect(find.byType(SoundifyErrorState), findsOneWidget);
    expect(attempts, 1);
    await tester.ensureVisible(find.text('تلاش مجدد'));
    await tester.tap(find.text('تلاش مجدد'));
    await tester.pumpAndSettle();
    expect(attempts, 2);
    final next = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'صفحه بعد'),
    );
    expect(next.onPressed, isNull);
    await tester.ensureVisible(find.text('صفحه قبل'));
    await tester.tap(find.text('صفحه قبل'));
    await tester.pumpAndSettle();
    expect(find.text('First track'), findsOneWidget);
    expect(find.byType(SoundifyErrorState), findsNothing);
  });

  testWidgets(
    'Narrow RTL empty page supports enlarged text and no false next',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final playback = TestPlaybackController();
      addTearDown(playback.dispose);
      await tester.pumpWidget(
        _host(
          playback: playback,
          scale: 2,
          load: (_) async =>
              const PaginatedTracks(results: [], count: 0, next: ''),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(MusicCategoryHeader), findsOneWidget);
      expect(find.text('۰ آهنگ در این مجموعه'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('آهنگی یافت نشد'),
        200,
        scrollable: find.descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        ),
      );
      expect(find.byType(SoundifyEmptyState), findsOneWidget);
      expect(find.byType(SoundifyPagination), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
