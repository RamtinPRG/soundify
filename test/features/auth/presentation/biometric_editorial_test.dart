import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/widgets/soundify_auth_header.dart';
import 'package:soundify/features/auth/presentation/biometric_unlock_screen.dart';

void main() {
  testWidgets(
    'Unlock keeps both authentication options available at large text scale',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 600);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(2)),
              child: child!,
            ),
            home: const BiometricUnlockScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(SoundifyAuthHeader), findsOneWidget);
      expect(find.text('ورود با اثر انگشت یا چهره'), findsOneWidget);
      final password = find.text('ورود با ایمیل و رمز عبور');
      await tester.ensureVisible(password);
      await tester.pumpAndSettle();
      expect(password.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
