import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:soundify/features/player/data/playback_controller.dart';
import 'package:soundify/features/playlists/data/models/playlist.dart';
import 'package:soundify/features/playlists/data/models/playlist_detail.dart';
import 'package:soundify/features/playlists/presentation/playlist_details_screen.dart';
import 'package:soundify/features/playlists/providers/playlists_providers.dart';
import 'package:soundify/features/tracks/data/models/track.dart';

import '../../../support/test_playback_controller.dart';

void main() {
  testWidgets('Mini-player is visible in playlist details during playback', (
    tester,
  ) async {
    final playback = TestPlaybackController(
      playing: true,
      tracks: const [
        Track(
          id: 'T-1',
          title: 'Currently Playing Song',
          artist: 'Test Artist',
          durationSeconds: 240,
        ),
      ],
    );

    addTearDown(playback.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          playbackControllerProvider.overrideWithValue(playback),

          playlistDetailsProvider.overrideWith(
            (ref, id) async => const PlaylistDetail(
              playlist: Playlist(id: 7, name: 'Test Playlist', trackCount: 0),
              tracks: [],
            ),
          ),
        ],
        child: const MaterialApp(home: PlaylistDetailsScreen(playlistId: 7)),
      ),
    );

    await tester.pumpAndSettle();

    // Playlist details are displayed.
    expect(find.text('Test Playlist'), findsOneWidget);

    // Mini-player is visible.
    expect(find.byKey(const ValueKey('mini-player')), findsOneWidget);

    expect(find.text('Currently Playing Song'), findsOneWidget);

    // Pause playback using the mini-player.
    await tester.tap(find.byTooltip('توقف موقت'));

    await tester.pumpAndSettle();

    expect(playback.isPlaying, isFalse);

    // Pausing does not hide the mini-player.
    expect(find.byKey(const ValueKey('mini-player')), findsOneWidget);

    // Stop playback.
    await playback.stop();
    await tester.pumpAndSettle();

    // Mini-player disappears.
    expect(find.byKey(const ValueKey('mini-player')), findsNothing);
  });
}
