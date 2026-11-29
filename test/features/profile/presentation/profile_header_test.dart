import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/features/profile/data/models/user_profile.dart';
import 'package:soundify/features/profile/presentation/widgets/profile_header.dart';

void main() {
  testWidgets('Profile header distinguishes unknown verification', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ProfileHeader(
            user: UserProfile(
              id: 1,
              username: 'demo',
              email: 'demo@example.com',
            ),
          ),
        ),
      ),
    );
    expect(find.text('@demo'), findsOneWidget);
    expect(find.text('وضعیت تأیید نامشخص'), findsOneWidget);
    expect(find.byKey(const ValueKey('profile-avatar')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
