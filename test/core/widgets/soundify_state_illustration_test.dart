import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/widgets/soundify_state_view.dart';

void main() {
  testWidgets('State illustrations retain caller icons and retry action', (
    tester,
  ) async {
    var retries = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              const SoundifyEmptyState(title: 'Empty', icon: Icons.search),
              SoundifyErrorState(onRetry: () => retries++),
            ],
          ),
        ),
      ),
    );
    expect(find.byType(SoundifyStateIllustration), findsNWidgets(2));
    expect(find.byIcon(Icons.search), findsOneWidget);
    expect(find.byIcon(Icons.cloud_off_rounded), findsOneWidget);
    await tester.tap(find.text('تلاش مجدد'));
    expect(retries, 1);
  });
}
