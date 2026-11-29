import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/features/auth/presentation/widgets/auth_code_field.dart';

void main() {
  test('Normalizes Persian and Arabic digits without losing leading zeros', () {
    expect(normalizeAuthDigits('۰١۲٣۴٥'), '012345');
    expect(normalizeAuthDigits('abc-0'), 'abc-0');
    expect(validateAuthCode('012345'), isNull);
    expect(validateAuthCode('12345'), isNotNull);
    expect(validateAuthCode('1234567'), isNotNull);
  });

  testWidgets('A pasted code remains one LTR accessible input', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AuthCodeField(
            controller: controller,
            enabled: true,
            label: 'کد تأیید',
          ),
        ),
      ),
    );
    final field = find.byType(TextField);
    expect(field, findsOneWidget);
    expect(tester.widget<TextField>(field).textDirection, TextDirection.ltr);
    await tester.enterText(field, '۰١۲٣۴٥7');
    await tester.pump();
    expect(controller.text, '012345');
    expect(tester.takeException(), isNull);
  });
}
