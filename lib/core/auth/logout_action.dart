import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/features/player/data/playback_controller.dart';

import 'session_controller.dart';

import 'package:soundify/features/auth/data/auth_repository.dart';

import '../../features/tracks/providers/tracks_providers.dart';
import '../../features/favorites/providers/favorites_providers.dart';
import '../../features/tracks/providers/search_tracks_provider.dart';
import '../../features/playlists/providers/playlists_providers.dart';

Future<void> logoutCurrentUser(BuildContext context, WidgetRef ref) async {
  final repository = ref.read(authRepositoryProvider);
  final session = ref.read(sessionControllerProvider);
  final container = ProviderScope.containerOf(context, listen: false);
  await ref.read(playbackControllerProvider).stop();

  try {
    await repository.logout();
  } catch (_) {
    // Local logout should still work when offline.
  }

  try {
    await session.logout();
    container.invalidate(favoriteTracksProvider);
    container.invalidate(trackDetailsProvider);
    container.invalidate(latestTracksProvider);
    container.invalidate(featuredTracksProvider);
    container.invalidate(searchTracksProvider);
    container.invalidate(playlistsProvider);
    container.invalidate(playlistDetailsProvider);
  } catch (_) {
    if (!context.mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('خروج از حساب انجام نشد')));
  }
}
