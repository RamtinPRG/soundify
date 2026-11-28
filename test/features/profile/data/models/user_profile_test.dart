import 'package:flutter_test/flutter_test.dart';

import 'package:soundify/features/profile/data/models/user_profile.dart';

void main() {
  test('Parses a complete user profile', () {
    final user = UserProfile.fromJson({
      'id': 1,
      'username': 'student01',
      'email': 'student@example.com',
      'display_name': 'Student Demo',
      'avatar_url': 'https://example.com/avatar.png',
      'is_verified': true,
      'created_at': '2026-11-13 12:00:00',
    });

    expect(user.id, 1);
    expect(user.username, 'student01');
    expect(user.email, 'student@example.com');
    expect(user.name, 'Student Demo');
    expect(user.isVerified, isTrue);
    expect(user.createdAt?.year, 2026);
    expect(user.createdAt?.month, 11);
    expect(user.createdAt?.day, 13);

    expect(user.avatarUri.toString(), 'https://example.com/avatar.png');
  });

  test('Falls back to username for missing display name', () {
    final user = UserProfile.fromJson({
      'id': 1,
      'username': 'student01',
      'email': 'student@example.com',
    });

    expect(user.name, 'student01');
    expect(user.avatarUri, isNull);
    expect(user.createdAt, isNull);
    expect(user.isVerified, isNull);
  });

  test('Handles invalid optional metadata', () {
    final user = UserProfile.fromJson({
      'id': 1,
      'username': 'student01',
      'email': 'student@example.com',
      'display_name': '   ',
      'avatar_url': 'invalid-url',
      'created_at': 'invalid-date',
    });

    expect(user.name, 'student01');
    expect(user.avatarUri, isNull);
    expect(user.createdAt, isNull);
  });

  test('Rejects unsupported avatar URL schemes', () {
    const user = UserProfile(
      id: 1,
      username: 'student01',
      email: 'student@example.com',
      avatarUrl: 'file:///avatar.png',
    );

    expect(user.avatarUri, isNull);
  });
}
