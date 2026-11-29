import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/favorites/providers/favorites_providers.dart';
import '../../features/player/data/playback_controller.dart';
import '../../features/playlists/providers/playlists_providers.dart';
import '../../features/profile/providers/profile_providers.dart';
import '../../features/search/presentation/artist_search_provider.dart';
import '../../features/tracks/providers/category_tracks_provider.dart';
import '../../features/tracks/providers/search_tracks_provider.dart';
import '../../features/tracks/providers/tracks_providers.dart';
import 'session_controller.dart';

// Installed at the application root, before the router's session listener.
final sessionCleanupProvider = Provider<void>((ref) {
  final session = ref.read(sessionControllerProvider);
  var previous = session.status;

  void invalidateAccountData() {
    ref.invalidate(favoriteTracksProvider);
    ref.invalidate(trackDetailsProvider);
    ref.invalidate(latestTracksProvider);
    ref.invalidate(featuredTracksProvider);
    ref.invalidate(searchTracksProvider);
    ref.invalidate(artistSearchTracksProvider);
    ref.invalidate(playlistsProvider);
    ref.invalidate(playlistDetailsProvider);
    ref.invalidate(categoryTracksProvider);
    ref.invalidate(userProfileProvider);
  }

  void onChanged() {
    final current = session.status;
    final old = previous;
    previous = current;

    if (current == SessionStatus.unauthenticated &&
        (old == SessionStatus.authenticated || old == SessionStatus.locked)) {
      if (old == SessionStatus.authenticated) {
        // stop() clears the queue synchronously before awaiting native audio.
        unawaited(
          ref.read(playbackControllerProvider).stop().catchError((Object _) {}),
        );
      }
      invalidateAccountData();
    } else if (current == SessionStatus.authenticated &&
        old == SessionStatus.unauthenticated) {
      // Clear any requests/cache entries made while the old route was exiting.
      invalidateAccountData();
    }
  }

  session.addListener(onChanged);
  ref.onDispose(() => session.removeListener(onChanged));
});
