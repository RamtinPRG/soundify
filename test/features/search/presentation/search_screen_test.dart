import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/features/search/presentation/search_screen.dart';
import 'package:soundify/features/tracks/data/models/paginated_tracks.dart';
import 'package:soundify/features/tracks/data/models/track.dart';
import 'package:soundify/features/tracks/providers/search_tracks_provider.dart';

Widget host(List<String> requests, {double scale = 1}) => ProviderScope(
  overrides: [
    searchTracksProvider.overrideWith((ref, args) async {
      requests.add(args.query);
      return PaginatedTracks(
        results: [Track(id: args.query, title: 'Result ${args.query}')],
      );
    }),
  ],
  child: MaterialApp(
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(scale)),
      child: child!,
    ),
    home: const Directionality(
      textDirection: TextDirection.rtl,
      child: SearchScreen(),
    ),
  ),
);

void main() {
  testWidgets('Debounce, submit, clear and history use the same search', (
    tester,
  ) async {
    final requests = <String>[];
    await tester.pumpWidget(host(requests));
    await tester.pumpAndSettle();
    expect(requests, isEmpty);
    final field = find.byKey(const ValueKey('search-input'));
    await tester.enterText(field, 'Co');
    await tester.pump(const Duration(milliseconds: 200));
    await tester.enterText(field, 'Coldplay');
    await tester.pump(const Duration(milliseconds: 400));
    expect(requests, isEmpty);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpAndSettle();
    expect(requests, ['Coldplay']);
    expect(find.text('Result Coldplay'), findsOneWidget);
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(field).focusNode!.hasFocus, isFalse);
    await tester.tap(find.byKey(const ValueKey('search-clear')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('recent-search-Coldplay')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('recent-search-Coldplay')));
    await tester.pumpAndSettle();
    expect(find.text('Result Coldplay'), findsOneWidget);
    expect(tester.widget<TextField>(field).focusNode!.hasFocus, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('IME composing text is not sent before composition ends', (
    tester,
  ) async {
    final requests = <String>[];
    await tester.pumpWidget(host(requests));
    await tester.pumpAndSettle();
    final field = find.byKey(const ValueKey('search-input'));
    await tester.showKeyboard(field);
    tester.testTextInput.updateEditingValue(
      const TextEditingValue(
        text: 'آهنگ',
        selection: TextSelection.collapsed(offset: 4),
        composing: TextRange(start: 0, end: 4),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));
    expect(requests, isEmpty);
    tester.testTextInput.updateEditingValue(
      const TextEditingValue(
        text: 'آهنگ',
        selection: TextSelection.collapsed(offset: 4),
      ),
    );
    await tester.pump(const Duration(milliseconds: 450));
    await tester.pumpAndSettle();
    expect(requests, ['آهنگ']);
    expect(tester.takeException(), isNull);
  });
}
