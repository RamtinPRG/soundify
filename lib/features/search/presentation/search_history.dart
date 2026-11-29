/// Session-local search history. No query is written to disk or sent to a
/// separate analytics service. Disposing the search screen clears this list.
class SearchHistory {
  SearchHistory({this.capacity = 8}) : assert(capacity > 0);

  final int capacity;
  final List<String> _entries = [];

  List<String> get entries => List.unmodifiable(_entries);

  void record(String text) {
    final query = text.trim();
    if (query.isEmpty) return;
    remove(query);
    _entries.insert(0, query);
    if (_entries.length > capacity) _entries.removeLast();
  }

  void remove(String query) {
    final key = query.trim().toLowerCase();
    _entries.removeWhere((entry) => entry.toLowerCase() == key);
  }

  void clear() => _entries.clear();
}
