import 'package:soundify/core/network/api_client.dart';

import '../models/user_profile.dart';

class ProfileRepository {
  const ProfileRepository(this._api);

  final ApiClient _api;

  Future<UserProfile> getProfile() async {
    final response = await _api.get('/users/me');

    final data = response.data;

    if (data is! Map<String, dynamic>) {
      throw const FormatException('Invalid user profile response');
    }

    return UserProfile.fromJson(data);
  }
}
