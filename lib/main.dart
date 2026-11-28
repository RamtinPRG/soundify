import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safe_device/safe_device.dart';
import 'package:safe_device/safe_device_config.dart';
import 'package:just_audio_background/just_audio_background.dart';

import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await JustAudioBackground.init(
    androidNotificationChannelId: 'soundify.channel.audio',
    androidNotificationChannelName: 'Soundify Playback',
    androidNotificationChannelDescription: 'Music playback controls',
    androidNotificationOngoing: true,
  );
  SafeDevice.init(const SafeDeviceConfig(mockLocationCheckEnabled: false));

  runApp(const ProviderScope(child: SoundifyApp()));
}
