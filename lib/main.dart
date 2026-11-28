import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safe_device/safe_device.dart';
import 'package:safe_device/safe_device_config.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:audio_session/audio_session.dart';

import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await JustAudioBackground.init(
    androidNotificationChannelId: 'soundify.channel.audio',
    androidNotificationChannelName: 'پخش موسیقی',
    androidNotificationChannelDescription: 'کنترل پخش موسیقی در Soundify',

    androidNotificationIcon: 'drawable/ic_stat_soundify',

    androidNotificationOngoing: true,
    androidNotificationClickStartsActivity: true,
    androidShowNotificationBadge: false,

    preloadArtwork: true,
    artDownscaleWidth: 512,
    artDownscaleHeight: 512,
  );

  final session = await AudioSession.instance;

  await session.configure(const AudioSessionConfiguration.music());

  SafeDevice.init(const SafeDeviceConfig(mockLocationCheckEnabled: false));

  runApp(const ProviderScope(child: SoundifyApp()));
}
