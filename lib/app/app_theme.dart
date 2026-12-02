// THE ONE FILE TO REBRAND THE APP.
//
// Every color, corner radius, spacing step and font the screens use comes from
// here. To make the app yours, change the values in [Brand], [AppSpacing] and
// [AppRadius]; the light and dark themes below are built from them. Screens
// never hard-code a color: they read `Theme.of(context).colorScheme`.
import 'package:flutter/material.dart';

/// Name, words, colors and font of the brand.
abstract final class Brand {
  /// Shown in the window / task switcher title.
  static const appName = 'Offline Starter Lite';

  /// The main brand color (a teal).
  /// Light mode uses it as the primary color as is.
  static const primary = Color(0xFF0B6E69);

  /// A light accent (a mint). Dark mode uses it
  /// as the primary color, so buttons stay readable on a dark background.
  static const accent = Color(0xFF9EE6DF);

  /// Text and icons on [accent] in dark mode.
  static const onAccent = Color(0xFF00201E);

  /// The font family, or null for the platform's own (Roboto on Android,
  /// San Francisco on iOS). To use another font, add its files under
  /// `fonts:` in pubspec.yaml and put the family name here.
  static const String? fontFamily = null;
}

/// Spacing steps, in logical pixels. Use these instead of numbers.
abstract final class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
  static const xxxl = 48.0;

  /// Padding around a screen's content.
  static const screen = EdgeInsets.symmetric(horizontal: xl, vertical: xxl);

  /// The widest a form gets on a tablet or desktop.
  static const formMaxWidth = 420.0;
}

/// Corner radii.
abstract final class AppRadius {
  static const field = 16.0;
  static const button = 16.0;
  static const card = 16.0;
}

/// Sizes that aren't spacing.
abstract final class AppSizes {
  static const buttonHeight = 56.0;
}

/// The app's light and dark themes, built from the values above.
abstract final class AppTheme {
  static ThemeData light() => _build(
    ColorScheme.fromSeed(
      seedColor: Brand.primary,
      primary: Brand.primary,
      onPrimary: Colors.white,
    ),
  );

  static ThemeData dark() => _build(
    ColorScheme.fromSeed(
      seedColor: Brand.primary,
      brightness: Brightness.dark,
      primary: Brand.accent,
      onPrimary: Brand.onAccent,
    ),
  );

  static ThemeData _build(ColorScheme colors) {
    final base = ThemeData(
      colorScheme: colors,
      useMaterial3: true,
      fontFamily: Brand.fontFamily,
    );
    final text = base.textTheme;
    final fieldBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.field),
      borderSide: BorderSide(color: colors.outlineVariant),
    );
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.button),
    );
    const buttonSize = Size.fromHeight(AppSizes.buttonHeight);
    final buttonText = text.titleMedium?.copyWith(fontWeight: FontWeight.w600);

    return base.copyWith(
      scaffoldBackgroundColor: colors.surface,
      textTheme: text.copyWith(
        headlineSmall: text.headlineSmall?.copyWith(
          fontWeight: FontWeight.w700,
          color: colors.onSurface,
        ),
        titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surfaceContainerHighest.withValues(alpha: 0.5),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.lg + 2,
        ),
        border: fieldBorder,
        enabledBorder: fieldBorder,
        focusedBorder: fieldBorder.copyWith(
          borderSide: BorderSide(color: colors.primary, width: 2),
        ),
        errorBorder: fieldBorder.copyWith(
          borderSide: BorderSide(color: colors.error),
        ),
        focusedErrorBorder: fieldBorder.copyWith(
          borderSide: BorderSide(color: colors.error, width: 2),
        ),
        prefixIconColor: colors.onSurfaceVariant,
        suffixIconColor: colors.onSurfaceVariant,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: buttonSize,
          shape: buttonShape,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: buttonSize,
          shape: buttonShape,
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
      ),
      // iOS and macOS are left out: they keep Flutter's default there.
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: _FadeSlideTransitions(),
          TargetPlatform.linux: _FadeSlideTransitions(),
          TargetPlatform.windows: _FadeSlideTransitions(),
        },
      ),
    );
  }
}

/// Screen changes on Android, Windows and Linux: the new screen fades in while
/// sliding up a little.
class _FadeSlideTransitions extends PageTransitionsBuilder {
  const _FadeSlideTransitions();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, 0.04),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}
