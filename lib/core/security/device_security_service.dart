import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safe_device/safe_device.dart';

class DeviceSecurityReport {
  const DeviceSecurityReport({
    required this.rootDetected,
    required this.emulatorDetected,
  });

  // Null means the check could not be completed.
  final bool? rootDetected;
  final bool? emulatorDetected;
}

class DeviceSecurityService {
  DeviceSecurityService({
    Future<bool> Function()? rootCheck,
    Future<bool> Function()? realDeviceCheck,
  }) : _rootCheck = rootCheck ?? (() => SafeDevice.isJailBroken),
       _realDeviceCheck = realDeviceCheck ?? (() => SafeDevice.isRealDevice);

  final Future<bool> Function() _rootCheck;
  final Future<bool> Function() _realDeviceCheck;

  Future<DeviceSecurityReport> check() async {
    bool? rooted;
    bool? emulator;

    try {
      rooted = await _rootCheck();
    } catch (_) {
      // Root status is unknown.
    }

    try {
      final isPhysicalDevice = await _realDeviceCheck();
      emulator = !isPhysicalDevice;
    } catch (_) {
      // Emulator status is unknown.
    }

    return DeviceSecurityReport(
      rootDetected: rooted,
      emulatorDetected: emulator,
    );
  }
}

final deviceSecurityServiceProvider = Provider<DeviceSecurityService>((ref) {
  return DeviceSecurityService();
});

final deviceSecurityReportProvider = FutureProvider<DeviceSecurityReport>((
  ref,
) {
  return ref.read(deviceSecurityServiceProvider).check();
});
