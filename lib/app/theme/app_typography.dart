import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// GramConnect Typography specifications from gramconnect_design_system.md
/// - Headings & Display: Afacad Flux
/// - Body & Labels: Instrument Sans
/// - Mono / Reference & Timestamps: Spline Sans Mono
class AppTypography {
  AppTypography._();

  static TextStyle displayLg({Color color = AppColors.onSurface}) {
    return TextStyle(
      fontFamily: 'Afacad Flux',
      fontSize: 36,
      fontWeight: FontWeight.w700,
      fontVariations: const [FontVariation('wght', 700)],
      height: 42 / 36,
      letterSpacing: -0.5,
      color: color,
    );
  }

  static TextStyle displayLgMobile({Color color = AppColors.onSurface}) {
    return TextStyle(
      fontFamily: 'Afacad Flux',
      fontSize: 30,
      fontWeight: FontWeight.w700,
      fontVariations: const [FontVariation('wght', 700)],
      height: 36 / 30,
      letterSpacing: -0.25,
      color: color,
    );
  }

  static TextStyle headlineLg({Color color = AppColors.onSurface}) {
    return TextStyle(
      fontFamily: 'Afacad Flux',
      fontSize: 28,
      fontWeight: FontWeight.w700,
      fontVariations: const [FontVariation('wght', 700)],
      height: 34 / 28,
      letterSpacing: -0.25,
      color: color,
    );
  }

  static TextStyle headlineMd({Color color = AppColors.onSurface}) {
    return TextStyle(
      fontFamily: 'Afacad Flux',
      fontSize: 22,
      fontWeight: FontWeight.w600,
      fontVariations: const [FontVariation('wght', 600)],
      height: 28 / 22,
      letterSpacing: 0,
      color: color,
    );
  }

  static TextStyle titleLg({Color color = AppColors.onSurface}) {
    return TextStyle(
      fontFamily: 'Afacad Flux',
      fontSize: 19,
      fontWeight: FontWeight.w600,
      fontVariations: const [FontVariation('wght', 600)],
      height: 26 / 19,
      letterSpacing: 0,
      color: color,
    );
  }

  static TextStyle titleMd({Color color = AppColors.onSurface}) {
    return TextStyle(
      fontFamily: 'Instrument Sans',
      fontSize: 16,
      fontWeight: FontWeight.w600,
      fontVariations: const [FontVariation('wght', 600)],
      height: 22 / 16,
      letterSpacing: 0,
      color: color,
    );
  }

  static TextStyle bodyLg({Color color = AppColors.onSurface}) {
    return TextStyle(
      fontFamily: 'Instrument Sans',
      fontSize: 16,
      fontWeight: FontWeight.w400,
      fontVariations: const [FontVariation('wght', 400)],
      height: 24 / 16,
      letterSpacing: 0,
      color: color,
    );
  }

  static TextStyle bodyMd({Color color = AppColors.onSurfaceVariant}) {
    return TextStyle(
      fontFamily: 'Instrument Sans',
      fontSize: 15,
      fontWeight: FontWeight.w400,
      fontVariations: const [FontVariation('wght', 400)],
      height: 22 / 15,
      letterSpacing: 0,
      color: color,
    );
  }

  static TextStyle labelLg({Color color = AppColors.onSurface}) {
    return TextStyle(
      fontFamily: 'Instrument Sans',
      fontSize: 15,
      fontWeight: FontWeight.w600,
      fontVariations: const [FontVariation('wght', 600)],
      height: 20 / 15,
      letterSpacing: 0.1,
      color: color,
    );
  }

  static TextStyle labelMd({Color color = AppColors.onSurfaceVariant}) {
    return TextStyle(
      fontFamily: 'Instrument Sans',
      fontSize: 13,
      fontWeight: FontWeight.w600,
      fontVariations: const [FontVariation('wght', 600)],
      height: 18 / 13,
      letterSpacing: 0.2,
      color: color,
    );
  }

  static TextStyle labelSm({Color color = AppColors.onSurfaceVariant}) {
    return TextStyle(
      fontFamily: 'Instrument Sans',
      fontSize: 12,
      fontWeight: FontWeight.w500,
      fontVariations: const [FontVariation('wght', 500)],
      height: 16 / 12,
      letterSpacing: 0.2,
      color: color,
    );
  }

  static TextStyle monoMd({Color color = AppColors.onSurface}) {
    return TextStyle(
      fontFamily: 'Spline Sans Mono',
      fontSize: 15,
      fontWeight: FontWeight.w500,
      fontVariations: const [FontVariation('wght', 500)],
      height: 20 / 15,
      letterSpacing: 0.5,
      color: color,
    );
  }
}
