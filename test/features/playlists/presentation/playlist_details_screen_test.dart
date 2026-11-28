import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:soundify/features/playlists/data/models/playlist.dart';
import 'package:soundify/features/playlists/data/models/playlist_detail.dart';
import 'package:soundify/features/playlists/presentation/playlist_details_screen.dart';
import 'package:soundify/features/playlists/providers/playlists_providers.dart';
import 'package:soundify/features/tracks/data/models/track.dart';
import 'package:soundify/features/player/data/playback_controller.dart';

import '../../../support/test_playback_controller.dart';

void main() {
  testWidgets('Displays playlist details and tracks', (tester) async {
    final playback = TestPlaybackController();

    addTearDown(playback.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          playlistDetailsProvider.overrideWith(
            (ref, id) async => const PlaylistDetail(
              playlist: Playlist(
                id: 7,
                name: 'Study Music',
                description: 'Focus playlist',
                trackCount: 1,
              ),
              tracks: [
                PlaylistTrack(
                  track: Track(
                    id: 'T-1',
                    title: 'Test Song',
                    artist: 'Test Artist',
                    durationSeconds: 180,
                  ),
                  position: 0,
                ),
              ],
            ),
          ),
          playbackControllerProvider.overrideWithValue(playback),
        ],
        child: const MaterialApp(home: PlaylistDetailsScreen(playlistId: 7)),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Study Music'), findsOneWidget);
    expect(find.text('Focus playlist'), findsOneWidget);
    expect(find.text('Test Song'), findsOneWidget);
    expect(find.text('Test Artist'), findsOneWidget);
    expect(find.text('3:00'), findsOneWidget);
    expect(find.text('پخش همه آهنگ‌ها'), findsOneWidget);
  });
}
