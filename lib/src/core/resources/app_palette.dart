import 'package:system_design/system_design.dart';

import 'app_colors.dart';

/// The kit's colour slots filled with [AppColors]: a white page and the brand purple, or near-black with the purple lifted.
///
/// Read it as `context.palette`; a kit widget reads the same instance through `context.sdTheme`.
final class AppPalette extends SDTheme {
  const AppPalette.light()
    : super(
        background: AppColors.white,
        surface: AppColors.white,
        ink: AppColors.ink,
        muted: AppColors.inkSoft,
        faint: AppColors.inkFaint,
        hint: AppColors.inkHint,
        line: AppColors.line,
        track: AppColors.cloud,
        segment: AppColors.cloud,
        segmentOn: AppColors.white,
        chip: AppColors.mist,
        primary: AppColors.brand,
        onPrimary: AppColors.white,
        accentSoft: AppColors.brandSoft,
        success: AppColors.green,
        successSoft: AppColors.greenSoft,
        warning: AppColors.amber,
        danger: AppColors.red,
        glassLight: AppColors.white,
      );

  const AppPalette.dark()
    : super(
        background: AppColors.night,
        surface: AppColors.nightRaised,
        ink: AppColors.moon,
        muted: AppColors.moonSoft,
        faint: AppColors.moonFaint,
        hint: AppColors.moonHint,
        line: AppColors.nightLine,
        track: AppColors.nightLine,
        segment: AppColors.nightHigh,
        segmentOn: AppColors.nightLine,
        chip: AppColors.nightHigh,
        primary: AppColors.brandOnDark,
        onPrimary: AppColors.white,
        accentSoft: AppColors.brandSoftOnDark,
        success: AppColors.greenOnDark,
        successSoft: AppColors.greenSoftOnDark,
        warning: AppColors.amberOnDark,
        danger: AppColors.redOnDark,
        glassLight: AppColors.white,
      );

  @override
  AppPalette copyWith() => this;

  /// Light and dark swap at once: nothing here is worth a blend.
  @override
  AppPalette lerp(covariant SDTheme? other, double t) =>
      t < 0.5 || other is! AppPalette ? this : other;
}
