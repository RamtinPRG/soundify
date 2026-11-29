import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/features/search/presentation/widgets/search_input.dart';

void main() {
  testWidgets('Search input resolves metadata direction and clears text', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Directionality(
            textDirection: TextDirection.rtl,
            child: SearchInput(
              controller: controller,
              onChanged: (_) {},
              onSubmitted: (_) {},
              onClear: controller.clear,
            ),
          ),
        ),
      ),
    );
    final field = find.byType(TextField);
    expect(find.byKey(const ValueKey('search-clear')), findsNothing);
    await tester.enterText(field, 'Coldplay');
    await tester.pump();
    expect(tester.widget<TextField>(field).textDirection, TextDirection.ltr);
    await tester.enterText(field, 'موسیقی');
    await tester.pump();
    expect(tester.widget<TextField>(field).textDirection, TextDirection.rtl);
    await tester.tap(find.byKey(const ValueKey('search-clear')));
    await tester.pump();
    expect(controller.text, isEmpty);
    expect(find.byKey(const ValueKey('search-clear')), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
