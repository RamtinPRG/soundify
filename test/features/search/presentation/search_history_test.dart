import 'package:flutter_test/flutter_test.dart';
import 'package:soundify/features/search/presentation/search_history.dart';

void main() {
  test('History trims, deduplicates, limits and clears queries', () {
    final history = SearchHistory(capacity: 3);
    for (final query in [' Coldplay ', ' ', 'بنان', 'Jazz', 'coldplay']) {
      history.record(query);
    }
    expect(history.entries, ['coldplay', 'Jazz', 'بنان']);
    history.record('Classical');
    expect(history.entries, ['Classical', 'coldplay', 'Jazz']);
    history.remove('COLDPLAY');
    expect(history.entries, ['Classical', 'Jazz']);
    expect(() => history.entries.add('x'), throwsUnsupportedError);
    history.clear();
    expect(history.entries, isEmpty);
  });
}
