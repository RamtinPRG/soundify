import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/features/search/presentation/widgets/search_suggestions.dart';
import 'package:soundify/features/tracks/data/models/music_category.dart';
import 'package:soundify/features/tracks/presentation/widgets/music_category_card.dart';

void main() {
  test('Suggestions match prefixes, omit exact matches and cap the list', () {
    expect(
      matchingSearchSuggestions([
        'Coldplay',
        'cold',
        'Colder',
        'Jazz',
      ], ' COLD '),
      ['Coldplay', 'Colder'],
    );
    expect(matchingSearchSuggestions(['Jazz'], ''), isEmpty);
    expect(
      matchingSearchSuggestions(['a1', 'a2', 'a3', 'a4', 'a5'], 'a'),
      hasLength(4),
    );
  });

  testWidgets('Discovery exposes real categories', (tester) async {
    MusicCategory? selected;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: SearchDiscovery(onCategory: (value) => selected = value),
          ),
        ),
      ),
    );
    expect(
      find.byType(MusicCategoryCard),
      findsNWidgets(MusicCategory.values.length),
    );
    await tester.tap(find.byKey(const ValueKey('category-featured')));
    expect(selected, MusicCategory.featured);
  });
}
