import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:soundify/core/network/api_provider.dart';

import '../data/models/user_profile.dart';
import '../data/repositories/profile_repository.dart';

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository(ref.watch(apiClientProvider));
});

final userProfileProvider = FutureProvider.autoDispose<UserProfile>((ref) {
  final repository = ref.watch(profileRepositoryProvider);

  return repository.getProfile();
});
