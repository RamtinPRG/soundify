import 'package:flutter_test/flutter_test.dart';

import 'package:soundify/core/security/device_security_service.dart';

void main() {
  group('DeviceSecurityService', () {
    test('detects a normal physical device', () async {
      final service = DeviceSecurityService(
        rootCheck: () async => false,
        realDeviceCheck: () async => true,
      );

      final report = await service.check();

      expect(report.rootDetected, false);
      expect(report.emulatorDetected, false);
    });

    test('detects root and emulator indicators', () async {
      final service = DeviceSecurityService(
        rootCheck: () async => true,
        realDeviceCheck: () async => false,
      );

      final report = await service.check();

      expect(report.rootDetected, true);
      expect(report.emulatorDetected, true);
    });

    test('handles failed checks independently', () async {
      final service = DeviceSecurityService(
        rootCheck: () async {
          throw Exception('Root check failed');
        },
        realDeviceCheck: () async => true,
      );

      final report = await service.check();

      expect(report.rootDetected, isNull);
      expect(report.emulatorDetected, false);
    });
  });
}
