import 'dart:math' as math;

import 'sizing.dart';

abstract final class SoundifyLayout {
  static bool useNavigationRail(double width) =>
      width >= SoundifySizing.navigationRailBreakpoint;

  /// Width is the local available space after padding, not the device width.
  /// The optional height cap keeps large artwork manageable in landscape.
  static double artworkSize({
    required double availableWidth,
    required double maximum,
    double? viewportHeight,
  }) {
    final cap = viewportHeight == null
        ? maximum
        : math.min(maximum, viewportHeight * 0.6);
    return math.max(0.0, math.min(availableWidth, cap));
  }
}
