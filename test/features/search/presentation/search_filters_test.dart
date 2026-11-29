import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/features/search/presentation/widgets/search_filters.dart';
import 'package:soundify/features/tracks/data/repositories/tracks_repository.dart';

void main() {
  testWidgets('Filter dialog applies trimmed artist and chosen ordering', (
    tester,
  ) async {
    SearchFilters? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await showDialog<SearchFilters>(
                  context: context,
                  builder: (_) => const SearchFiltersDialog(
                    initial: SearchFilters(ordering: TrackOrdering.oldest),
                  ),
                );
              },
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('search-artist-filter')),
      '  Coldplay  ',
    );
    await tester.tap(find.text('اعمال'));
    await tester.pumpAndSettle();
    expect(result?.artist, 'Coldplay');
    expect(result?.ordering, TrackOrdering.oldest);
    expect(result?.isDefault, isFalse);
  });
}
