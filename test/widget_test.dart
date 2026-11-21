import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:soundify/app.dart';
import 'package:soundify/core/storage/token_storage.dart';

class FakeTokenStorage extends TokenStorage {
  FakeTokenStorage(this.accessToken);

  final String? accessToken;

  @override
  Future<String?> getAccessToken() async => accessToken;

  @override
  Future<bool> isBiometricEnabled() async => false;
}

void main() {
  testWidgets('Shows login when no token exists', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          tokenStorageProvider.overrideWithValue(FakeTokenStorage(null)),
        ],
        child: const SoundifyApp(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('ورود به Soundify'), findsOneWidget);
  });

  testWidgets('Restores home when a token exists', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          tokenStorageProvider.overrideWithValue(
            FakeTokenStorage('test-token'),
          ),
        ],
        child: const SoundifyApp(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('به Soundify خوش آمدید!'), findsOneWidget);
  });
}
