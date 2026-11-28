import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/features/tracks/presentation/widgets/music_categories.dart';

void main() {
  testWidgets('Category cards stack when system text is enlarged', (
    tester,
  ) async {
    Future<void> render(double scale) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(scale)),
              child: const Center(
                child: SizedBox(
                  width: 320,
                  child: SingleChildScrollView(child: MusicCategories()),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    final first = find.byKey(const ValueKey('category-featured'));
    final second = find.byKey(const ValueKey('category-latest'));

    await render(1);
    expect(tester.getTopLeft(first).dy, tester.getTopLeft(second).dy);

    await render(2);
    expect(
      tester.getTopLeft(second).dy,
      greaterThan(tester.getTopLeft(first).dy),
    );
    expect(tester.takeException(), isNull);
  });
}
