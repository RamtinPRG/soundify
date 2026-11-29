import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/widgets/soundify_busy_indicator.dart';

void main() {
  testWidgets('Busy indicator responds to reduced motion and ticker changes', (
    tester,
  ) async {
    Future<void> render(bool reduced, bool ticker) => tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MediaQuery(
            data: MediaQueryData(disableAnimations: reduced),
            child: TickerMode(
              enabled: ticker,
              child: const SoundifyBusyIndicator(),
            ),
          ),
        ),
      ),
    );
    await render(false, true);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await render(true, true);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byIcon(Icons.hourglass_empty_rounded), findsOneWidget);
    await render(false, false);
    expect(find.byIcon(Icons.hourglass_empty_rounded), findsOneWidget);
    await tester.pumpAndSettle();
    await render(false, true);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
