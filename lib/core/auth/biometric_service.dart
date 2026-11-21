import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

class BiometricService {
  BiometricService({LocalAuthentication? auth})
    : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  Future<bool> canUseBiometrics() async {
    final supported = await _auth.canCheckBiometrics;

    if (!supported) return false;

    final enrolled = await _auth.getAvailableBiometrics();

    return enrolled.isNotEmpty;
  }

  Future<bool> authenticate() {
    return _auth.authenticate(
      localizedReason: 'برای ورود به Soundify هویت خود را تأیید کنید',
      biometricOnly: true,
      persistAcrossBackgrounding: true,
    );
  }
}

final biometricServiceProvider = Provider<BiometricService>((ref) {
  return BiometricService();
});
