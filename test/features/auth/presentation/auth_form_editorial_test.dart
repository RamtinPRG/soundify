import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/features/auth/presentation/auth_form.dart';

void main() {
  testWidgets('Login fields remain LTR and password visibility is accessible', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: AuthForm(isRegister: false)),
      ),
    );
    final email = find.byType(TextField).first;
    final password = find.byType(TextField).last;
    expect(tester.widget<TextField>(email).textDirection, TextDirection.ltr);
    expect(tester.widget<TextField>(password).obscureText, isTrue);
    await tester.ensureVisible(find.byTooltip('نمایش رمز عبور'));
    await tester.tap(find.byTooltip('نمایش رمز عبور'));
    await tester.pump();
    expect(tester.widget<TextField>(password).obscureText, isFalse);
    expect(find.byTooltip('پنهان کردن رمز عبور'), findsOneWidget);
  });

  testWidgets(
    'Registration still validates required fields before calling the API',
    (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(home: AuthForm(isRegister: true)),
        ),
      );
      final submit = find.widgetWithText(FilledButton, 'ثبت‌نام');
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(find.text('نام کاربری را وارد کنید'), findsOneWidget);
      expect(find.text('ایمیل را وارد کنید'), findsOneWidget);
      expect(find.text('رمز عبور را وارد کنید'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
