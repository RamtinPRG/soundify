import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:soundify/features/player/data/playback_controller.dart';
import 'package:soundify/features/profile/data/models/user_profile.dart';
import 'package:soundify/features/profile/presentation/profile_screen.dart';
import 'package:soundify/features/profile/providers/profile_providers.dart';
import 'package:soundify/features/tracks/data/models/track.dart';

import '../../../support/test_playback_controller.dart';

void main() {
  final user = UserProfile(
    id: 1,
    username: 'student01',
    email: 'student@example.com',
    displayName: 'Student Demo',
    isVerified: true,
    createdAt: DateTime(2026, 11, 13),
  );

  Future<void> render(
    WidgetTester tester,
    TestPlaybackController playback,
  ) async {
    await tester.binding.setSurfaceSize(const Size(430, 1000));

    addTearDown(() => tester.binding.setSurfaceSize(null));

    addTearDown(playback.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          userProfileProvider.overrideWith((ref) async => user),

          playbackControllerProvider.overrideWithValue(playback),
        ],
        child: const MaterialApp(home: ProfileScreen()),
      ),
    );

    await tester.pumpAndSettle();
  }

  testWidgets('Displays authenticated user information', (tester) async {
    await render(tester, TestPlaybackController());

    expect(find.text('Student Demo'), findsOneWidget);

    expect(find.text('@student01'), findsOneWidget);

    expect(find.text('student@example.com'), findsOneWidget);

    expect(find.text('حساب تأیید شده'), findsOneWidget);

    expect(find.text('2026/11/13'), findsOneWidget);

    expect(find.text('تنظیمات امنیتی'), findsOneWidget);

    expect(find.text('خروج از حساب کاربری'), findsOneWidget);
  });

  testWidgets('Displays mini-player during playback', (tester) async {
    await render(
      tester,
      TestPlaybackController(
        playing: true,
        tracks: const [
          Track(
            id: 'T-1',
            title: 'Currently Playing Song',
            artist: 'Artist A',
            durationSeconds: 240,
          ),
        ],
      ),
    );

    expect(find.byKey(const ValueKey('mini-player')), findsOneWidget);

    expect(find.text('Currently Playing Song'), findsOneWidget);
  });

  testWidgets('Cancelling logout keeps profile open', (tester) async {
    await render(tester, TestPlaybackController());

    await tester.ensureVisible(find.text('خروج از حساب کاربری'));

    await tester.tap(find.text('خروج از حساب کاربری'));

    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsOneWidget);

    await tester.tap(find.text('انصراف'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);

    expect(find.byType(ProfileScreen), findsOneWidget);
  });
}
