import 'package:flutter/material.dart';

import 'package:insol8_mobile/theme/app_colors.dart';
import 'package:insol8_mobile/theme/app_text_styles.dart';
import 'package:insol8_mobile/widgets/auth/auth_motion.dart';
import 'package:insol8_mobile/widgets/auth/brand_mark.dart';

/// Back arrow, logo, title and subtitle shared by Log In, Sign up and
/// Forgot Password. Spacing follows the Figma frames, measured from the
/// bottom of the status bar.
class AuthHeader extends StatelessWidget {
  const AuthHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.onBack,
    this.compact = false,
    this.step = 0,
    this.variant,
  });

  final String title;
  final String subtitle;

  /// Defaults to popping the route.
  final VoidCallback? onBack;

  /// Tighter gaps, for tall content on a short phone.
  final bool compact;

  /// Which step the title describes; see [StepTransition].
  final int step;
  final Object? variant;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: Transform.translate(
            // The arrow sits 12 left of the content edge in Figma.
            offset: const Offset(-12, 0),
            child: IconButton(
              onPressed: onBack ?? () => Navigator.of(context).maybePop(),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.tightFor(width: 37, height: 37),
              style: IconButton.styleFrom(
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              icon: const Icon(Icons.arrow_back_ios_new, size: 22),
              color: Colors.black,
              tooltip: 'Back',
            ),
          ),
        ),
        const SizedBox(height: 3),
        // Stays in place while one auth page replaces another.
        const Hero(tag: 'auth-logo', child: BrandMark(size: 69)),
        SizedBox(height: compact ? 26 : 49),
        StepTransition(
          step: step,
          variant: variant,
          child: Column(
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppTextStyles.title,
              ),
              SizedBox(height: compact ? 14 : 29),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 7),
                child: Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.subtitle,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// "Need help? … Contact Support" under a hairline, at the bottom of the
/// Forgot Password screens.
class AuthNeedHelpFooter extends StatelessWidget {
  const AuthNeedHelpFooter({super.key, required this.onContactSupport});

  final VoidCallback onContactSupport;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(color: AppColors.divider, thickness: 0.5, height: 0.5),
        const SizedBox(height: 30),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 7),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Need help?',
                style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 14),
              Text(
                'If you’re having trouble accessing your account, contact the '
                'InSOL8 support team.',
                style: AppTextStyles.caption,
              ),
              const SizedBox(height: 28),
              GestureDetector(
                onTap: onContactSupport,
                child: Text(
                  'Contact Support',
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
