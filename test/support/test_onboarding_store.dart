import 'package:soundify/features/onboarding/data/onboarding_store.dart';

class TestOnboardingStore implements OnboardingStore {
  TestOnboardingStore({this.completed = false, this.failOnSave = false});

  bool completed;
  bool failOnSave;

  int saveCount = 0;

  @override
  Future<bool> isCompleted() async {
    return completed;
  }

  @override
  Future<void> markCompleted() async {
    saveCount++;

    if (failOnSave) {
      throw StateError('Failed to save preference');
    }

    completed = true;
  }
}
