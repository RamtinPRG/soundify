import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/features/search/presentation/widgets/search_results.dart';
import 'package:soundify/features/tracks/data/models/paginated_tracks.dart';
import 'package:soundify/features/tracks/data/models/track.dart';
import 'package:soundify/features/tracks/presentation/widgets/soundify_track_tile.dart';

void main() {
  testWidgets('Result rows show metadata, count and preserve selection', (
    tester,
  ) async {
    const track = Track(
      id: 'one',
      title: 'Song',
      artist: 'Artist',
      album: 'Album',
    );
    Track? selected;
    var next = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              SearchResults(
                data: const PaginatedTracks(
                  results: [track],
                  count: 42,
                  next: 'next',
                ),
                page: 1,
                onTrackTap: (value) => selected = value,
                onNext: () => next = true,
              ),
            ],
          ),
        ),
      ),
    );
    expect(find.text('تعداد نتایج: ۴۲'), findsOneWidget);
    expect(find.text('Artist • Album'), findsOneWidget);
    await tester.tap(find.byType(SoundifyTrackTile));
    expect(selected, same(track));
    await tester.tap(find.text('صفحه بعد'));
    expect(next, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Empty later page permits returning to previous page', (
    tester,
  ) async {
    var previous = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              SearchResults(
                data: const PaginatedTracks(results: [], next: ''),
                page: 2,
                onTrackTap: (_) {},
                onPrevious: () => previous = true,
              ),
            ],
          ),
        ),
      ),
    );
    expect(find.text('آهنگی پیدا نشد'), findsOneWidget);
    await tester.tap(find.text('صفحه قبل'));
    expect(previous, isTrue);
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'صفحه بعد'))
          .onPressed,
      isNull,
    );
  });
}
