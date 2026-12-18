import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:insol8_mobile/theme/app_colors.dart';

/// Named text styles from the Figma type scale, so screens share one set of
/// sizes instead of hard-coding them.
abstract final class AppTextStyles {
  /// Screen titles: "Welcome Back!", "Create your Account". Sora 24 bold.
  static TextStyle get title => GoogleFonts.sora(
    color: AppColors.ink,
    fontSize: 24,
    height: 30.2 / 24,
    fontWeight: FontWeight.w700,
  );

  /// Step questions inside a flow: "What's your name?". Sora 24 regular
  /// with the key words in bold.
  static TextStyle get stepTitle => title.copyWith(fontWeight: FontWeight.w400);

  /// Centered header titles ("Branch Setup") and card titles. Sora 16 bold.
  static TextStyle get heading => GoogleFonts.sora(
    color: AppColors.ink,
    fontSize: 16,
    height: 20.2 / 16,
    fontWeight: FontWeight.w700,
  );

  /// Main button labels. Sora 16 bold.
  static TextStyle get button => heading.copyWith(color: Colors.white);

  /// Subtitles under screen titles and field labels. Work Sans 14.
  static TextStyle get subtitle => GoogleFonts.workSans(
    color: AppColors.ink,
    fontSize: 14,
    height: 16.4 / 14,
    fontWeight: FontWeight.w400,
  );

  /// Get Started and Log In buttons use Work Sans 14 bold.
  static TextStyle get action => subtitle.copyWith(fontWeight: FontWeight.w700);

  /// Field text, descriptions and footers. Work Sans 13.
  static TextStyle get body => GoogleFonts.workSans(
    color: AppColors.ink,
    fontSize: 13,
    height: 15.2 / 13,
    fontWeight: FontWeight.w400,
  );

  /// Small notes, step labels, checkbox labels. Work Sans 10.
  static TextStyle get caption => GoogleFonts.workSans(
    color: AppColors.ink,
    fontSize: 10,
    height: 11.7 / 10,
    fontWeight: FontWeight.w400,
  );
}
