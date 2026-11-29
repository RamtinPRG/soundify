import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/preferences/application_preferences.dart';
import 'package:soundify/core/preferences/preference_frame.dart';

class _MemoryStore implements ApplicationPreferenceStore {
  bool value = false;
  bool fail = false;

  @override
  Future<bool> readReducedMotion() async => value;

  @override
  Future<void> writeReducedMotion(bool enabled) async {
    if (fail) throw StateError('write failed');
    value = enabled;
  }
}

void main() {
  test(
    'Storage initialization failures are recoverable and retryable',
    () async {
      var attempts = 0;
      final store = SharedApplicationPreferenceStore(
        createPreferences: () {
          attempts++;
          throw StateError('Preferences platform unavailable');
        },
      );
      final preferences = ApplicationPreferences(store);
      addTearDown(preferences.dispose);

      expect(attempts, 0);
      await preferences.restore();
      expect(attempts, 1);
      expect(preferences.failed, isTrue);
      expect(preferences.ready, isFalse);
      expect(preferences.busy, isFalse);
      expect(preferences.reducedMotion, isFalse);

      await preferences.restore();
      expect(attempts, 2);
      expect(preferences.failed, isTrue);
      expect(preferences.busy, isFalse);
    },
  );

  test('Preferences persist changes and retain state on failure', () async {
    final store = _MemoryStore();
    final preferences = ApplicationPreferences(store);
    addTearDown(preferences.dispose);
    await preferences.restore();
    expect(preferences.ready, isTrue);
    await preferences.setReducedMotion(true);
    expect(store.value, isTrue);
    final restored = ApplicationPreferences(store);
    addTearDown(restored.dispose);
    await restored.restore();
    expect(restored.reducedMotion, isTrue);
    store.fail = true;
    await restored.setReducedMotion(false);
    expect(restored.reducedMotion, isTrue);
    expect(restored.failed, isTrue);
    expect(restored.busy, isFalse);
  });

  testWidgets('App preference combines with system reduced motion', (
    tester,
  ) async {
    final preferences = ApplicationPreferences(_MemoryStore());
    addTearDown(preferences.dispose);
    await preferences.restore();
    Future<void> render(bool system) => tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: system),
          child: SoundifyPreferenceFrame(
            preferences: preferences,
            child: Builder(
              builder: (context) => Text(
                MediaQuery.disableAnimationsOf(context) ? 'Reduced' : 'Normal',
              ),
            ),
          ),
        ),
      ),
    );
    await render(false);
    expect(find.text('Normal'), findsOneWidget);
    await preferences.setReducedMotion(true);
    await tester.pump();
    expect(find.text('Reduced'), findsOneWidget);
    await preferences.setReducedMotion(false);
    await render(true);
    expect(find.text('Reduced'), findsOneWidget);
  });
}
