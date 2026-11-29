import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/features/onboarding/data/onboarding_store.dart';
import 'package:soundify/features/onboarding/presentation/onboarding_screen.dart';

import '../../../support/test_onboarding_store.dart';

void main() {
  testWidgets('Onboarding navigation honors reduced motion', (tester) async {
    final store = TestOnboardingStore();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [onboardingStoreProvider.overrideWithValue(store)],
        child: MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          home: const OnboardingScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('بعدی'));
    await tester.pumpAndSettle();
    expect(find.text('کتابخانه مخصوص تو'), findsOneWidget);
    final indicator = tester.widget<AnimatedContainer>(
      find.byType(AnimatedContainer).first,
    );
    expect(indicator.duration, Duration.zero);
    expect(store.completed, isFalse);
    expect(tester.takeException(), isNull);
  });
}
