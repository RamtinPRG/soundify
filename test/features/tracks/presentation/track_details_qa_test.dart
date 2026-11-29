import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/soundify_theme.dart';
import 'package:soundify/core/widgets/soundify_state_view.dart';
import 'package:soundify/features/player/data/playback_controller.dart';
import 'package:soundify/features/tracks/data/models/track.dart';
import 'package:soundify/features/tracks/presentation/track_details_screen.dart';
import 'package:soundify/features/tracks/providers/tracks_providers.dart';

import '../../../support/test_playback_controller.dart';

Widget host(
  TestPlaybackController playback,
  Future<Track> Function(String) load, {
  double scale = 1,
}) => ProviderScope(
  retry: (retryCount, error) => null,
  overrides: [
    playbackControllerProvider.overrideWithValue(playback),
    trackDetailsProvider.overrideWith((ref, id) => load(id)),
  ],
  child: MaterialApp(
    theme: SoundifyTheme.dark,
    locale: const Locale('fa'),
    supportedLocales: const [Locale('fa')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(disableAnimations: true, textScaler: TextScaler.linear(scale)),
      child: child!,
    ),
    home: const TrackDetailsScreen(id: 'one'),
  ),
);

void main() {
  testWidgets('Track details uses shared error presentation and retries', (
    tester,
  ) async {
    final playback = TestPlaybackController();
    addTearDown(playback.dispose);
    var calls = 0;
    await tester.pumpWidget(
      host(playback, (id) async {
        if (++calls == 1) throw StateError('offline');
        return Track(id: id, title: 'Recovered track');
      }),
    );
    await tester.pumpAndSettle();
    expect(find.byType(SoundifyErrorState), findsOneWidget);
    await tester.tap(find.text('تلاش مجدد'));
    await tester.pumpAndSettle();
    expect(calls, 2);
    expect(find.byType(SoundifyErrorState), findsNothing);
    expect(find.text('Recovered track'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('Track details resolves mixed metadata and keeps durations LTR', (
    tester,
  ) async {
    final playback = TestPlaybackController();
    addTearDown(playback.dispose);
    await tester.pumpWidget(
      host(
        playback,
        (id) async => Track(
          id: id,
          title: '  2026 — Blue  ',
          artist: 'خواننده',
          album: '  ',
          durationSeconds: 90,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.text('2026 — Blue')).textDirection,
      TextDirection.ltr,
    );
    expect(
      tester.widget<Text>(find.text('خواننده')).textDirection,
      TextDirection.rtl,
    );
    expect(find.text('نامشخص'), findsOneWidget);
    expect(
      tester.widget<Text>(find.text('1:30')).textDirection,
      TextDirection.ltr,
    );
    expect(tester.takeException(), isNull);
  });
  testWidgets('Narrow enlarged-text details stack metadata without overflow', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final playback = TestPlaybackController();
    addTearDown(playback.dispose);
    const album = 'A long album title with several words';
    await tester.pumpWidget(
      host(
        playback,
        (id) async =>
            Track(id: id, title: 'A song', album: album, durationSeconds: 90),
        scale: 2,
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(album));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text(album)).dy,
      greaterThan(tester.getTopLeft(find.text('آلبوم')).dy),
    );
    expect(find.text(album).hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
