import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:soundify/features/tracks/data/models/paginated_tracks.dart';
import 'package:soundify/features/tracks/data/repositories/tracks_repository.dart';
import 'package:soundify/features/tracks/providers/search_tracks_provider.dart';

void main() {
  test('Unused search results are disposed and fetched again', () async {
    var loads = 0;
    var disposals = 0;
    final container = ProviderContainer(
      overrides: [
        searchTracksProvider.overrideWith((ref, args) async {
          loads++;
          ref.onDispose(() => disposals++);
          return const PaginatedTracks(results: []);
        }),
      ],
    );
    addTearDown(container.dispose);

    final provider = searchTracksProvider((
      query: 'example',
      ordering: TrackOrdering.newest,
      page: 1,
    ));

    final first = container.listen(provider, (_, _) {});
    await container.read(provider.future);
    expect(loads, 1);
    expect(disposals, 0);

    first.close();
    await container.pump();
    expect(disposals, 1);

    final second = container.listen(provider, (_, _) {});
    await container.read(provider.future);
    expect(loads, 2);
    second.close();
  });
}
