import 'package:flutter/widgets.dart';

abstract final class AppSpacing {
  static const pageHorizontal = 36.0;

  /// Side margin on auth screens: 46 on Figma's 402 wide phone, scaled down
  /// on narrower phones so the content keeps its proportions.
  static double authHorizontal(BuildContext context) =>
      (MediaQuery.sizeOf(context).width * 46 / 402).clamp(24.0, 46.0);
  static const pageVertical = 36.0;
  static const pageHeaderTop = 18.0;
  static const pageHeaderHeight = 48.0;
  static const pageHeaderSlotWidth = 48.0;
  static const sectionGap = 20.0;
  static const contentGap = 12.0;
  static const branchSetupTop = 8.0;
  static const branchSetupBottom = 52.0;

  /// Text fields and code boxes.
  static const fieldHeight = 56.0;

  /// Main buttons.
  static const buttonHeight = 50.0;
  static const radius = 16.0;
}
