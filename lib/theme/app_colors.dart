import 'package:flutter/material.dart';

/// Brand palette, matching the InSOL8 Figma color styles.
abstract final class AppColors {
  static const background = Color(0xFFFDFDFD);
  static const surface = Color(0xFFFFFFFF);

  /// Headings and primary text on auth and onboarding screens.
  static const ink = Color(0xFF240800);
  static const body = Color(0xFF674E45);

  /// Secondary text: helper notes, footers, card captions.
  static const muted = Color(0xFF7A6A60);
  static const primary = Color(0xFFE96B3A);
  static const primaryDark = Color(0xFFE95425);

  /// The end of the brand gradient on Get Started and welcome buttons.
  static const primaryDeep = Color(0xFFB6401F);

  /// The logo's own orange.
  static const brandMark = Color(0xFFFF3C00);
  static const sectionLabel = Color(0xFFF9B18A);
  static const googleButton = Color(0xFFB6401F);
  static const field = Color(0xFFFFE8D8);

  /// Placeholder text: ink at 40%.
  static const fieldHint = Color(0x66240800);

  /// Light tinted panels such as plan and summary cards.
  static const tint = Color(0xFFFFF6F0);
  static const tintBorder = Color(0xFFFFE0CF);
  static const disabled = Color(0xFFD3C5BC);

  /// Unreached sign-up steps.
  static const inactive = Color(0xFFD9D9D9);
  static const inactiveIcon = Color(0xFF919191);
  static const inactiveLabel = Color(0xFFADADAD);
  static const checkbox = Color(0xFF9A8579);

  /// Hairline dividers ("Or" rule, Need help? rule).
  static const divider = Color(0x80171310);
  static const error = Color(0xFFB3261E);

  /// A requirement that is met, such as a password checklist line.
  static const success = Color(0xFF2E8B57);
  static const errorSurface = Color(0xFFFFF0EE);
  static const dashboardCard = Color(0xFFFFF7F1);
  static const dashboardBorder = Color(0xFFFFE4D5);
  static const dashboardIconBackground = Color(0xFFFFE9DC);
}
