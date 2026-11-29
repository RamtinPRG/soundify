import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/soundify_theme.dart';
import 'package:soundify/core/widgets/soundify_skeleton.dart';
import 'package:soundify/features/home/presentation/widgets/home_track_lists.dart';
import 'package:soundify/features/tracks/data/models/track.dart';
import 'package:soundify/features/tracks/presentation/widgets/track_artwork.dart';

const tracks = [
  Track(id: 'first', title: 'First Song', artist: 'Artist A'),
  Track(id: 'second', title: 'آهنگ دوم', artist: 'هنرمند'),
  Track(id: 'third', title: 'Third Song', artist: 'Artist C'),
];

Widget host(
  Widget child, {
  double scale = 1,
  bool reduced = false,
  TextDirection direction = TextDirection.rtl,
}) => MaterialApp(
  theme: SoundifyTheme.dark,
  home: Scaffold(
    body: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(scale),
          disableAnimations: reduced,
        ),
        child: Directionality(
          textDirection: direction,
          child: SingleChildScrollView(child: child),
        ),
      ),
    ),
  ),
);

Finder card(String id) => find.byKey(ValueKey('featured-card-$id'));

void main() {
  testWidgets('RTL carousel shows the next card and opens the selected track', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    Track? opened;
    await tester.pumpWidget(
      host(
        HomeFeaturedTrackList(
          tracks: tracks,
          onTrackTap: (track) => opened = track,
        ),
      ),
    );
    await tester.pumpAndSettle();
    final viewport = tester.getRect(find.byType(ListView));
    final first = tester.getRect(card('first'));
    final second = tester.getRect(card('second'));
    expect(first.right, closeTo(viewport.right, 0.1));
    expect(second.right, lessThan(first.left));
    expect(second.right, greaterThan(viewport.left));
    expect(second.left, lessThan(viewport.left));
    expect(
      tester.widget<Text>(find.text('First Song')).textDirection,
      TextDirection.ltr,
    );
    expect(
      tester.widget<Text>(find.text('First Song')).textAlign,
      TextAlign.right,
    );
    await tester.tap(card('first'));
    expect(opened?.id, 'first');
    expect(tester.takeException(), isNull);
  });

  testWidgets('Manual controls respect endpoints and reduced motion', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      host(
        HomeFeaturedTrackList(tracks: tracks, onTrackTap: (_) {}),
        reduced: true,
      ),
    );
    await tester.pumpAndSettle();
    final previous = find.widgetWithIcon(IconButton, Icons.arrow_back);
    final next = find.widgetWithIcon(IconButton, Icons.arrow_forward);
    IconButton button(Finder finder) => tester.widget<IconButton>(finder);
    expect(button(previous).onPressed, isNull);
    expect(button(next).onPressed, isNotNull);
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(button(previous).onPressed, isNotNull);
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(button(next).onPressed, isNull);
    await tester.tap(previous);
    await tester.pumpAndSettle();
    expect(button(next).onPressed, isNotNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('LTR carousel supports drag and animated controls', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      host(
        HomeFeaturedTrackList(tracks: tracks, onTrackTap: (_) {}),
        direction: TextDirection.ltr,
      ),
    );
    await tester.pumpAndSettle();
    final list = find.byType(ListView);
    final scrollable = find.descendant(
      of: list,
      matching: find.byType(Scrollable),
    );
    final position = tester.state<ScrollableState>(scrollable).position;
    expect(
      tester.getRect(card('first')).left,
      closeTo(tester.getRect(list).left, 0.1),
    );
    await tester.drag(list, const Offset(-100, 0));
    await tester.pumpAndSettle();
    expect(position.pixels, greaterThan(0));
    final previous = find.widgetWithIcon(IconButton, Icons.arrow_back);
    final before = position.pixels;
    await tester.tap(previous);
    await tester.pumpAndSettle();
    expect(position.pixels, lessThan(before));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Wide viewport fits the collection without unnecessary controls',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(900, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        host(HomeFeaturedTrackList(tracks: tracks, onTrackTap: (_) {})),
      );
      await tester.pumpAndSettle();
      expect(find.byTooltip('آهنگ‌های منتخب بعدی'), findsNothing);
      expect(tester.getSize(card('first')).width, 248);
      expect(tester.getRect(card('third')).left, greaterThanOrEqualTo(0));
      // Resize the same mounted list to a narrow window.
      await tester.binding.setSurfaceSize(const Size(320, 800));
      await tester.pumpAndSettle();
      expect(find.byTooltip('آهنگ‌های منتخب بعدی'), findsOneWidget);
      expect(tester.getSize(card('first')).width, closeTo(230.4, 0.1));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Loading and loaded artwork share geometry at enlarged text', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(host(const HomeFeaturedSkeleton(), scale: 2));
    await tester.pumpAndSettle();
    final loadingHeight = tester.getSize(find.byType(ListView)).height;
    final artworkSize = tester.getSize(find.byType(SoundifySkeleton).first);
    await tester.pumpWidget(
      host(HomeFeaturedTrackList(tracks: tracks, onTrackTap: (_) {}), scale: 2),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getSize(find.byType(ListView)).height,
      closeTo(loadingHeight, 0.1),
    );
    expect(tester.getSize(find.byType(TrackArtwork).first), artworkSize);
    expect(tester.takeException(), isNull);
  });
}
