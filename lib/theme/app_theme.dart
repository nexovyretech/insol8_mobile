import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:insol8_mobile/routes/app_routes.dart';
import 'package:insol8_mobile/theme/app_colors.dart';
import 'package:insol8_mobile/theme/app_spacing.dart';
import 'package:insol8_mobile/theme/app_text_styles.dart';
import 'package:insol8_mobile/widgets/auth/auth_motion.dart';

abstract final class AppTheme {
  static ThemeData get light {
    final soraTextTheme = GoogleFonts.soraTextTheme().copyWith(
      headlineSmall: GoogleFonts.sora(
        color: AppColors.ink,
        fontSize: 23,
        height: 1.2,
        fontWeight: FontWeight.w700,
      ),
      titleLarge: GoogleFonts.sora(
        color: AppColors.ink,
        fontSize: 24,
        height: 1.2,
        fontWeight: FontWeight.w700,
      ),
      bodyMedium: GoogleFonts.workSans(
        color: AppColors.body,
        fontSize: 13,
        height: 1.3,
        fontWeight: FontWeight.w400,
      ),
      labelLarge: GoogleFonts.sora(fontSize: 15, fontWeight: FontWeight.w700),
      // TextField input text.
      bodyLarge: AppTextStyles.body,
    );

    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        onPrimary: Colors.white,
        surface: AppColors.surface,
        onSurface: AppColors.ink,
        error: AppColors.error,
      ),
      textTheme: soraTextTheme,
      fontFamily: GoogleFonts.sora().fontFamily,
      appBarTheme: AppBarTheme(
        centerTitle: true,
        toolbarHeight: AppSpacing.pageHeaderHeight,
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: GoogleFonts.sora(
          color: AppColors.ink,
          fontSize: 18,
          height: 1.2,
          fontWeight: FontWeight.w700,
        ),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: _AppPageTransitionsBuilder(),
          TargetPlatform.iOS: _AppPageTransitionsBuilder(),
          TargetPlatform.macOS: _AppPageTransitionsBuilder(),
          TargetPlatform.windows: _AppPageTransitionsBuilder(),
          TargetPlatform.linux: _AppPageTransitionsBuilder(),
          TargetPlatform.fuchsia: _AppPageTransitionsBuilder(),
        },
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.field,
        hintStyle: AppTextStyles.body.copyWith(color: AppColors.fieldHint),
        // 20 + 15.2 line + 20 keeps fields at the Figma height of 56.
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 23,
          vertical: 20,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),
      ),
    );
  }
}

/// Animates the auth pages; every other page appears instantly.
class _AppPageTransitionsBuilder extends PageTransitionsBuilder {
  const _AppPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => AppRoutes.animated.contains(route.settings.name)
      ? AuthPageTransition(
          animation: animation,
          secondaryAnimation: secondaryAnimation,
          child: child,
        )
      : child;
}
