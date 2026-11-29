import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/features/profile/presentation/widgets/profile_settings.dart';

void main() {
  testWidgets('Busy settings disable account actions', (tester) async {
    var calls = 0;
    Future<void> render(bool busy) => tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ProfileSettings(
            busy: busy,
            onSecurity: () => calls++,
            onLogout: () => calls++,
          ),
        ),
      ),
    );
    await render(false);
    await tester.tap(find.text('تنظیمات امنیتی'));
    expect(calls, 1);
    await render(true);
    await tester.tap(find.text('خروج از حساب کاربری'));
    expect(calls, 1);
  });
}
