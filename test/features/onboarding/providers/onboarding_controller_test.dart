import 'package:flutter_test/flutter_test.dart';

import 'package:soundify/features/onboarding/providers/onboarding_controller.dart';

import '../../../support/test_onboarding_store.dart';

void main() {
  test('Requires onboarding on first launch', () async {
    final store = TestOnboardingStore();
    final controller = OnboardingController(store);

    addTearDown(controller.dispose);

    expect(controller.status, OnboardingStatus.loading);

    await controller.restore();

    expect(controller.status, OnboardingStatus.required);
  });

  test('Skips onboarding for returning users', () async {
    final store = TestOnboardingStore(completed: true);

    final controller = OnboardingController(store);

    addTearDown(controller.dispose);

    await controller.restore();

    expect(controller.status, OnboardingStatus.completed);
  });

  test('Saves completion and restores it later', () async {
    final store = TestOnboardingStore();

    final controller = OnboardingController(store);

    addTearDown(controller.dispose);

    await controller.restore();
    await controller.complete();

    expect(store.completed, isTrue);
    expect(store.saveCount, 1);

    expect(controller.status, OnboardingStatus.completed);

    final restored = OnboardingController(store);

    addTearDown(restored.dispose);

    await restored.restore();

    expect(restored.status, OnboardingStatus.completed);
  });

  test('Does not complete onboarding when saving fails', () async {
    final store = TestOnboardingStore(failOnSave: true);

    final controller = OnboardingController(store);

    addTearDown(controller.dispose);

    await controller.restore();

    await expectLater(controller.complete(), throwsStateError);

    expect(controller.status, OnboardingStatus.required);

    expect(controller.isSaving, isFalse);
    expect(store.completed, isFalse);
  });
}
