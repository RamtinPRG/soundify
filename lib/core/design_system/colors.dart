import 'package:material_ui/material_ui.dart';

abstract final class SoundifyColors {
  static const canvas = Color(0xFF101015);
  static const surface = Color(0xFF1B1B24);
  static const surfaceRaised = Color(0xFF22222C);
  static const surfaceOverlay = Color(0xFF292933);
  static const outline = Color(0xFF787485);
  static const outlineSubtle = Color(0xFF34333F);

  static const primary = Color(0xFFB9A5F5);
  static const onPrimary = Color(0xFF171125);
  static const primaryContainer = Color(0xFF382D53);
  static const onPrimaryContainer = Color(0xFFE7DDFF);
  static const textPrimary = Color(0xFFF5F3FA);
  static const textSecondary = Color(0xFFA7A3B2);
  static const disabled = Color(0xFF777383);
  static const pressed = Color(0xFFA391D8);

  static const success = Color(0xFF93D9B1);
  static const warning = Color(0xFFF2CA84);
  static const error = Color(0xFFFFB4B1);
  static const favorite = Color(0xFFF0A5C2);
  static const information = primary;

  static const featured = Color(0xFF322845);
  static const onFeatured = Color(0xFFCEB9FA);
  static const latest = Color(0xFF1C3433);
  static const onLatest = Color(0xFF92CFBF);
  static const shortest = Color(0xFF3B2F28);
  static const onShortest = Color(0xFFE7BC92);
  static const longest = Color(0xFF253247);
  static const onLongest = Color(0xFFADC8F5);
  static const allTracks = Color(0xFF2C2B38);
  static const onAllTracks = Color(0xFFC7C3D7);
}

/// Semantic roles outside Material's ColorScheme.
@immutable
class SoundifySemanticColors extends ThemeExtension<SoundifySemanticColors> {
  const SoundifySemanticColors({
    this.success = SoundifyColors.success,
    this.warning = SoundifyColors.warning,
    this.favorite = SoundifyColors.favorite,
    this.information = SoundifyColors.information,
  });

  final Color success;
  final Color warning;
  final Color favorite;
  final Color information;

  @override
  SoundifySemanticColors copyWith({
    Color? success,
    Color? warning,
    Color? favorite,
    Color? information,
  }) => SoundifySemanticColors(
    success: success ?? this.success,
    warning: warning ?? this.warning,
    favorite: favorite ?? this.favorite,
    information: information ?? this.information,
  );

  @override
  SoundifySemanticColors lerp(SoundifySemanticColors? other, double t) {
    if (other == null) return this;
    return SoundifySemanticColors(
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      favorite: Color.lerp(favorite, other.favorite, t)!,
      information: Color.lerp(information, other.information, t)!,
    );
  }
}
