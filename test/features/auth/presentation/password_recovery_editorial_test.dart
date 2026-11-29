import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/features/auth/presentation/forgot_password_screen.dart';
import 'package:soundify/features/auth/presentation/widgets/auth_code_field.dart';

void main() {
  testWidgets(
    'Existing-code recovery preserves the email and validates the code',
    (tester) async {
      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: ForgotPasswordScreen())),
      );
      expect(find.text('مرحله ۱ از ۲ · ایمیل'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'test@example.com');
      final existing = find.text('قبلاً کد دریافت کرده‌ام');
      await tester.ensureVisible(existing);
      await tester.tap(existing);
      await tester.pumpAndSettle();
      expect(find.text('مرحله ۲ از ۲ · رمز جدید'), findsOneWidget);
      expect(
        tester.widget<SelectableText>(find.byType(SelectableText)).data,
        'test@example.com',
      );
      expect(find.byType(AuthCodeField), findsOneWidget);
      final submit = find.widgetWithText(FilledButton, 'تغییر رمز عبور');
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(find.text('کد باید ۶ رقم باشد'), findsOneWidget);
      final change = find.text('تغییر ایمیل');
      await tester.ensureVisible(change);
      await tester.tap(change);
      await tester.pumpAndSettle();
      expect(find.text('مرحله ۱ از ۲ · ایمیل'), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'test@example.com',
      );
      expect(tester.takeException(), isNull);
    },
  );
}
