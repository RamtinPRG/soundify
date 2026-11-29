import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/features/profile/presentation/widgets/security_status_tile.dart';

void main() {
  testWidgets('Security report distinguishes unknown and detected status', (
    tester,
  ) async {
    Future<void> render(bool? detected) => tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SecurityStatusTile(
            title: 'Root',
            detected: detected,
            detectedMessage: 'Detected',
            normalMessage: 'Not detected',
          ),
        ),
      ),
    );
    await render(null);
    expect(find.text('وضعیت نامشخص'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_outline), findsNothing);
    await render(true);
    expect(find.text('Detected'), findsOneWidget);
    await render(false);
    expect(find.text('Not detected'), findsOneWidget);
  });
}
