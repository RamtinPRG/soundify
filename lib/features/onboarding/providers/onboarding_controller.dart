import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/onboarding_store.dart';

enum OnboardingStatus { loading, required, completed }

class OnboardingController extends ChangeNotifier {
  OnboardingController(this._store);

  final OnboardingStore _store;

  OnboardingStatus _status = OnboardingStatus.loading;

  bool _saving = false;
  bool _disposed = false;

  OnboardingStatus get status => _status;
  bool get isSaving => _saving;

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  Future<void> restore() async {
    try {
      final completed = await _store.isCompleted();

      if (_disposed) return;

      _status = completed
          ? OnboardingStatus.completed
          : OnboardingStatus.required;
    } catch (_) {
      if (_disposed) return;

      // If reading preferences fails, allow the
      // user to complete onboarding again.
      _status = OnboardingStatus.required;
    }

    _notify();
  }

  Future<void> complete() async {
    if (_disposed || _saving || _status != OnboardingStatus.required) {
      return;
    }

    _saving = true;
    _notify();

    try {
      await _store.markCompleted();

      if (_disposed) return;

      _status = OnboardingStatus.completed;
    } finally {
      _saving = false;
      _notify();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

final onboardingControllerProvider = Provider<OnboardingController>((ref) {
  final controller = OnboardingController(ref.watch(onboardingStoreProvider));

  ref.onDispose(controller.dispose);

  unawaited(controller.restore());

  return controller;
});
