import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safe_device/safe_device.dart';
import 'package:safe_device/safe_device_config.dart';

import 'app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  SafeDevice.init(const SafeDeviceConfig(mockLocationCheckEnabled: false));

  runApp(const ProviderScope(child: SoundifyApp()));
}
