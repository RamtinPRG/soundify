import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soundify/features/search/presentation/artist_search_provider.dart';
import 'package:soundify/features/tracks/data/models/paginated_tracks.dart';
import 'package:soundify/features/tracks/data/repositories/tracks_repository.dart';

void main() {
  test(
    'Artist searches isolate filters and dispose unobserved results',
    () async {
      final loads = <ArtistSearchArgs, int>{};
      final disposals = <ArtistSearchArgs, int>{};
      final container = ProviderContainer(
        overrides: [
          artistSearchTracksProvider.overrideWith((ref, args) async {
            loads.update(args, (n) => n + 1, ifAbsent: () => 1);
            ref.onDispose(
              () => disposals.update(args, (n) => n + 1, ifAbsent: () => 1),
            );
            return const PaginatedTracks(results: []);
          }),
        ],
      );
      addTearDown(container.dispose);
      const a = (
        query: 'song',
        artist: 'A',
        ordering: TrackOrdering.newest,
        page: 1,
      );
      const b = (
        query: 'song',
        artist: 'B',
        ordering: TrackOrdering.newest,
        page: 1,
      );
      final first = artistSearchTracksProvider(a);
      final second = artistSearchTracksProvider(b);
      final subA = container.listen(first, (_, _) {});
      final subB = container.listen(second, (_, _) {});
      await container.read(first.future);
      await container.read(second.future);
      expect(loads, {a: 1, b: 1});
      subA.close();
      await container.pump();
      expect(disposals[a], 1);
      expect(disposals[b], isNull);
      final reopened = container.listen(first, (_, _) {});
      await container.read(first.future);
      expect(loads[a], 2);
      expect(loads[b], 1);
      reopened.close();
      subB.close();
    },
  );
}
