import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract interface class ApplicationPreferenceStore {
  Future<bool> readReducedMotion();
  Future<void> writeReducedMotion(bool enabled);
}

class SharedApplicationPreferenceStore implements ApplicationPreferenceStore {
  SharedApplicationPreferenceStore({
    SharedPreferencesAsync Function()? createPreferences,
  }) : _createPreferences =
           createPreferences ?? (() => SharedPreferencesAsync());

  static const reducedMotionKey = 'soundify_reduce_motion';
  final SharedPreferencesAsync Function() _createPreferences;
  SharedPreferencesAsync? _instance;

  // Initialize inside the asynchronous operations, not during provider build.
  // If initialization throws, keep the instance null so restore can retry.
  SharedPreferencesAsync get _preferences => _instance ??= _createPreferences();

  @override
  Future<bool> readReducedMotion() async =>
      await _preferences.getBool(reducedMotionKey) ?? false;

  @override
  Future<void> writeReducedMotion(bool enabled) async {
    await _preferences.setBool(reducedMotionKey, enabled);
  }
}

/// Device-local presentation preferences, not account or security settings.
class ApplicationPreferences extends ChangeNotifier {
  ApplicationPreferences(this._store);

  final ApplicationPreferenceStore _store;
  bool _reducedMotion = false;
  bool _busy = false;
  bool _ready = false;
  bool _failed = false;
  bool _disposed = false;

  bool get reducedMotion => _reducedMotion;
  bool get busy => _busy;
  bool get ready => _ready;
  bool get failed => _failed;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> restore() async {
    if (_disposed || _busy || _ready) return;
    _busy = true;
    _failed = false;
    _notify();
    try {
      final value = await _store.readReducedMotion();
      if (_disposed) return;
      _reducedMotion = value;
      _ready = true;
    } catch (_) {
      _failed = true;
    } finally {
      _busy = false;
      _notify();
    }
  }

  Future<void> setReducedMotion(bool enabled) async {
    if (_disposed || _busy || !_ready || enabled == _reducedMotion) return;
    _busy = true;
    _failed = false;
    _notify();
    try {
      await _store.writeReducedMotion(enabled);
      if (!_disposed) _reducedMotion = enabled;
    } catch (_) {
      _failed = true;
    } finally {
      _busy = false;
      _notify();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

final applicationPreferenceStoreProvider = Provider<ApplicationPreferenceStore>(
  (ref) => SharedApplicationPreferenceStore(),
);

final applicationPreferencesProvider = Provider<ApplicationPreferences>((ref) {
  final preferences = ApplicationPreferences(
    ref.watch(applicationPreferenceStoreProvider),
  );
  ref.onDispose(preferences.dispose);
  unawaited(preferences.restore());
  return preferences;
});
