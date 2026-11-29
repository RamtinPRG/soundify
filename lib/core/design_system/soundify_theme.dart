import 'package:material_ui/material_ui.dart';

import 'colors.dart';
import 'shapes.dart';
import 'sizing.dart';
import 'spacing.dart';
import 'system_ui.dart';
import 'typography.dart';

abstract final class SoundifyTheme {
  static final colorScheme =
      ColorScheme.fromSeed(
        seedColor: SoundifyColors.primary,
        brightness: Brightness.dark,
      ).copyWith(
        primary: SoundifyColors.primary,
        onPrimary: SoundifyColors.onPrimary,
        primaryContainer: SoundifyColors.primaryContainer,
        onPrimaryContainer: SoundifyColors.onPrimaryContainer,
        secondary: SoundifyColors.primary,
        onSecondary: SoundifyColors.onPrimary,
        secondaryContainer: SoundifyColors.primaryContainer,
        onSecondaryContainer: SoundifyColors.onPrimaryContainer,
        surface: SoundifyColors.canvas,
        onSurface: SoundifyColors.textPrimary,
        onSurfaceVariant: SoundifyColors.textSecondary,
        surfaceDim: SoundifyColors.canvas,
        surfaceBright: SoundifyColors.surfaceOverlay,
        surfaceContainerLowest: SoundifyColors.canvas,
        surfaceContainerLow: SoundifyColors.surface,
        surfaceContainer: SoundifyColors.surface,
        surfaceContainerHigh: SoundifyColors.surfaceRaised,
        surfaceContainerHighest: SoundifyColors.surfaceOverlay,
        outline: SoundifyColors.outline,
        outlineVariant: SoundifyColors.outlineSubtle,
        error: SoundifyColors.error,
        onError: const Color(0xFF351719),
        errorContainer: const Color(0xFF54282C),
        onErrorContainer: SoundifyColors.error,
        surfaceTint: Colors.transparent,
      );

  static final _buttonShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(SoundifyShapes.md),
  );

  static OutlineInputBorder _inputBorder(Color color, {double width = 1}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(SoundifyShapes.md),
        borderSide: BorderSide(color: color, width: width),
      );

  static final dark = ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    fontFamily: SoundifyTypography.fontFamily,
    textTheme: SoundifyTypography.textTheme,
    scaffoldBackgroundColor: SoundifyColors.canvas,
    disabledColor: SoundifyColors.disabled,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    extensions: const [SoundifySemanticColors()],
    appBarTheme: AppBarThemeData(
      systemOverlayStyle: SoundifySystemUi.overlayStyle,
      backgroundColor: SoundifyColors.canvas,
      foregroundColor: SoundifyColors.textPrimary,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      // Keep default toolbar height until responsive headers are introduced.
      titleTextStyle: SoundifyTypography.sectionTitle.copyWith(
        color: SoundifyColors.textPrimary,
      ),
    ),
    cardTheme: CardThemeData(
      color: SoundifyColors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(SoundifyShapes.lg),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: _buttonShape,
        minimumSize: const Size(48, SoundifySizing.primaryButtonHeight),
        textStyle: SoundifyTypography.button,
        padding: const EdgeInsets.symmetric(
          horizontal: SoundifySpacing.md,
          vertical: SoundifySpacing.xs,
        ),
        disabledBackgroundColor: SoundifyColors.surfaceOverlay,
        disabledForegroundColor: SoundifyColors.disabled,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: _buttonShape,
        minimumSize: const Size(48, SoundifySizing.secondaryButtonHeight),
        textStyle: SoundifyTypography.button,
        side: const BorderSide(color: SoundifyColors.outline),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        shape: _buttonShape,
        minimumSize: const Size(48, SoundifySizing.touchTarget),
        textStyle: SoundifyTypography.button,
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: SoundifyColors.surface,
      constraints: const BoxConstraints(minHeight: SoundifySizing.inputHeight),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: SoundifySpacing.md,
        vertical: SoundifySpacing.md,
      ),
      hintStyle: SoundifyTypography.body.copyWith(
        color: SoundifyColors.textSecondary,
      ),
      border: _inputBorder(SoundifyColors.outline),
      enabledBorder: _inputBorder(SoundifyColors.outline),
      focusedBorder: _inputBorder(SoundifyColors.primary, width: 2),
      errorBorder: _inputBorder(SoundifyColors.error),
      focusedErrorBorder: _inputBorder(SoundifyColors.error, width: 2),
      disabledBorder: _inputBorder(SoundifyColors.outlineSubtle),
    ),
    dividerTheme: const DividerThemeData(
      color: SoundifyColors.outlineSubtle,
      thickness: 1,
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: SoundifyColors.surface,
      surfaceTintColor: Colors.transparent,
      indicatorColor: SoundifyColors.primaryContainer,
      elevation: 0,
      // Compact navigation and text-scaling behavior are implemented in 2.1.
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: SoundifyColors.surfaceOverlay,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(SoundifyShapes.xl),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: SoundifyColors.surfaceOverlay,
      modalBackgroundColor: SoundifyColors.surfaceOverlay,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(SoundifyShapes.xl),
        ),
      ),
      dragHandleColor: SoundifyColors.textSecondary,
      dragHandleSize: Size(
        SoundifySizing.dragHandleWidth,
        SoundifySizing.dragHandleHeight,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: SoundifyColors.surfaceOverlay,
      contentTextStyle: SoundifyTypography.body.copyWith(
        color: SoundifyColors.textPrimary,
      ),
      actionTextColor: SoundifyColors.primary,
      shape: _buttonShape,
      behavior: SnackBarBehavior.floating,
    ),
  );
}
