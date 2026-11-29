import 'package:material_ui/material_ui.dart';

abstract final class SoundifyMotion {
  static const fast = Duration(milliseconds: 120);
  static const standard = Duration(milliseconds: 200);
  static const emphasized = Duration(milliseconds: 320);
  static const atmospheric = Duration(milliseconds: 500);
  static const curve = Cubic(0.2, 0.75, 0.25, 1);

  static Duration durationOf(BuildContext context, Duration duration) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
}
