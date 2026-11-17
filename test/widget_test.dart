import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soundify/app.dart';

void main() {
  testWidgets('Login screen loads', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: SoundifyApp()));

    await tester.pumpAndSettle();

    expect(find.text('ورود به Soundify'), findsOneWidget);
    expect(find.text('حساب ندارید؟ ثبت‌نام'), findsOneWidget);
  });
}
