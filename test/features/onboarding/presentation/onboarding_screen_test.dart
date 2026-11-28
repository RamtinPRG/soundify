import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:soundify/features/onboarding/data/onboarding_store.dart';
import 'package:soundify/features/onboarding/presentation/onboarding_screen.dart';

import '../../../support/test_onboarding_store.dart';

void main() {
  Future<void> render(WidgetTester tester, TestOnboardingStore store) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [onboardingStoreProvider.overrideWithValue(store)],
        child: const MaterialApp(home: OnboardingScreen()),
      ),
    );

    await tester.pumpAndSettle();
  }

  testWidgets('Navigates through introduction and completes', (tester) async {
    final store = TestOnboardingStore();

    await render(tester, store);

    expect(find.text('موسیقی، همیشه همراه تو'), findsOneWidget);

    await tester.tap(find.text('بعدی'));
    await tester.pumpAndSettle();

    expect(find.text('کتابخانه مخصوص تو'), findsOneWidget);

    await tester.tap(find.text('قبلی'));
    await tester.pumpAndSettle();

    expect(find.text('موسیقی، همیشه همراه تو'), findsOneWidget);

    await tester.tap(find.text('بعدی'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('بعدی'));
    await tester.pumpAndSettle();

    expect(find.text('تجربه‌ای ساده و امن'), findsOneWidget);

    await tester.tap(find.text('شروع کنیم'));
    await tester.pumpAndSettle();

    expect(store.completed, isTrue);
    expect(store.saveCount, 1);
  });

  testWidgets('Skipping saves completion', (tester) async {
    final store = TestOnboardingStore();

    await render(tester, store);

    await tester.tap(find.text('رد کردن'));
    await tester.pumpAndSettle();

    expect(store.completed, isTrue);
    expect(store.saveCount, 1);
  });
}
