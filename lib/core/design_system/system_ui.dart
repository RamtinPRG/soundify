import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

abstract final class SoundifySystemUi {
  /// Midnight Editorial is always dark, irrespective of the device theme.
  static const overlayStyle = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarDividerColor: Colors.transparent,
    systemNavigationBarIconBrightness: Brightness.light,
    systemStatusBarContrastEnforced: false,
    // Keep Android's contrast protection for three-button navigation.
    systemNavigationBarContrastEnforced: true,
  );
}
