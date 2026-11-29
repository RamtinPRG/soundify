import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/widgets/soundify_artwork_reveal.dart';

void main() {
  testWidgets('Asynchronous artwork replaces placeholder within fixed bounds', (
    tester,
  ) async {
    Future<void> render(
      bool ready, {
      bool reduced = false,
      bool sync = false,
    }) => tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MediaQuery(
            data: MediaQueryData(disableAnimations: reduced),
            child: SizedBox.square(
              dimension: 100,
              child: SoundifyArtworkReveal(
                ready: ready,
                synchronouslyLoaded: sync,
                image: const ColoredBox(
                  key: ValueKey('image'),
                  color: Colors.blue,
                ),
                placeholder: const ColoredBox(
                  key: ValueKey('placeholder'),
                  color: Colors.grey,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await render(false);
    expect(find.byKey(const ValueKey('placeholder')), findsOneWidget);
    await render(true);
    expect(find.byKey(const ValueKey('image')), findsOneWidget);
    expect(
      tester.getSize(find.byType(SoundifyArtworkReveal)),
      const Size(100, 100),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('placeholder')), findsNothing);
    await render(true, reduced: true);
    expect(find.byType(AnimatedSwitcher), findsNothing);
    await render(true, sync: true);
    expect(find.byType(AnimatedSwitcher), findsNothing);
  });
}
