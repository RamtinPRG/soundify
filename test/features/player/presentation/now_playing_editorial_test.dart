import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/soundify_theme.dart';
import 'package:soundify/core/widgets/soundify_state_view.dart';
import 'package:soundify/features/player/data/playback_controller.dart';
import 'package:soundify/features/player/presentation/now_playing_screen.dart';
import 'package:soundify/features/player/presentation/widgets/now_playing_header.dart';
import 'package:soundify/features/player/presentation/widgets/playback_controls.dart';
import 'package:soundify/features/tracks/data/models/track.dart';

import '../../../support/test_playback_controller.dart';

const tracks = [
  Track(
    id: 'first',
    title: 'First Song',
    artist: 'هنرمند اول',
    album: 'First Album',
    durationSeconds: 240,
  ),
  Track(id: 'second', title: 'آهنگ دوم', durationSeconds: 180),
];

Widget host(TestPlaybackController controller, {double scale = 1}) =>
    ProviderScope(
      overrides: [playbackControllerProvider.overrideWithValue(controller)],
      child: MaterialApp(
        theme: SoundifyTheme.dark,
        locale: const Locale('fa'),
        supportedLocales: const [Locale('fa')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            disableAnimations: true,
            textScaler: TextScaler.linear(scale),
          ),
          child: child!,
        ),
        home: const NowPlayingScreen(),
      ),
    );

void main() {
  testWidgets('Portrait player uses centered bidirectional metadata', (
    tester,
  ) async {
    final controller = TestPlaybackController(tracks: tracks);
    addTearDown(controller.dispose);
    await tester.binding.setSurfaceSize(const Size(390, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(host(controller));
    await tester.pumpAndSettle();
    final title = tester.widget<Text>(
      find.byKey(const ValueKey('now-playing-title')),
    );
    expect(title.data, 'First Song');
    expect(title.textDirection, TextDirection.ltr);
    expect(title.textAlign, TextAlign.center);
    final metadata = find.byType(NowPlayingMetadata);
    final artist = tester.widget<Text>(
      find.descendant(of: metadata, matching: find.text('هنرمند اول')),
    );
    expect(artist.textDirection, TextDirection.rtl);
    expect(find.text('First Album'), findsOneWidget);
    final artwork = tester.getSize(
      find.byKey(const ValueKey('now-playing-artwork')),
    );
    expect(artwork.width, artwork.height);
    expect(artwork.width, closeTo(358, 0.1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Landscape composition adapts without changing playback', (
    tester,
  ) async {
    final controller = TestPlaybackController(tracks: tracks, playing: true);
    addTearDown(controller.dispose);
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(390, 900);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(host(controller));
    await tester.pumpAndSettle();
    final composition = find.byKey(const ValueKey('now-playing-composition'));
    expect(tester.widget<Flex>(composition).direction, Axis.vertical);
    tester.view.physicalSize = const Size(900, 430);
    await tester.pumpAndSettle();
    expect(tester.widget<Flex>(composition).direction, Axis.horizontal);
    final artwork = tester.getRect(
      find.byKey(const ValueKey('now-playing-artwork')),
    );
    final panel = tester.getRect(find.byType(NowPlayingMetadata));
    expect(
      MediaQuery.sizeOf(tester.element(composition)),
      const Size(900, 430),
    );
    expect(artwork.width, closeTo(258, 0.1));
    expect(artwork.height, closeTo(258, 0.1));
    expect(artwork.left, greaterThanOrEqualTo(panel.right));
    expect(controller.currentIndex, 0);
    expect(controller.isPlaying, isTrue);
    expect(tester.takeException(), isNull);
    tester.view.physicalSize = const Size(390, 900);
    await tester.pumpAndSettle();
    expect(tester.widget<Flex>(composition).direction, Axis.vertical);
    expect(controller.currentIndex, 0);
  });

  testWidgets('Narrow player with enlarged text remains scrollable', (
    tester,
  ) async {
    final controller = TestPlaybackController(tracks: tracks);
    addTearDown(controller.dispose);
    await tester.binding.setSurfaceSize(const Size(320, 650));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(host(controller, scale: 2));
    await tester.pumpAndSettle();
    expect(find.byType(PlaybackControls), findsOneWidget);
    final play = find.byTooltip('پخش');
    await tester.ensureVisible(play);
    await tester.pumpAndSettle();
    await tester.tap(play);
    await tester.pumpAndSettle();
    expect(controller.isPlaying, isTrue);
    await tester.scrollUntilVisible(
      find.text('۱ از ۲'),
      180,
      scrollable: find
          .descendant(
            of: find.byType(CustomScrollView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('۱ از ۲'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('queue-item-1')),
      180,
      scrollable: find
          .descendant(
            of: find.byType(CustomScrollView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.byKey(const ValueKey('queue-item-1')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Stopping playback restores the shared empty state', (
    tester,
  ) async {
    final controller = TestPlaybackController(tracks: tracks);
    addTearDown(controller.dispose);
    await tester.pumpWidget(host(controller));
    await tester.pumpAndSettle();
    await controller.stop();
    await tester.pumpAndSettle();
    expect(find.byType(SoundifyEmptyState), findsOneWidget);
    expect(find.text('هیچ آهنگی در حال پخش نیست'), findsOneWidget);
    expect(find.byType(PlaybackControls), findsNothing);
    expect(find.byKey(const ValueKey('now-playing-artwork')), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
