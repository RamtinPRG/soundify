import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/paginated_playlists.dart';
import '../data/models/playlist_detail.dart';
import '../data/repositories/playlists_repository.dart';

final playlistsProvider = FutureProvider.autoDispose
    .family<PaginatedPlaylists, int>((ref, page) async {
      final repository = ref.watch(playlistsRepositoryProvider);

      return repository.getPlaylists(page: page, pageSize: 20);
    });

final playlistDetailsProvider = FutureProvider.autoDispose
    .family<PlaylistDetail, int>((ref, id) async {
      final repository = ref.watch(playlistsRepositoryProvider);

      return repository.getPlaylist(id);
    });
