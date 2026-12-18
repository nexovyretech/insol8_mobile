import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:insol8_mobile/theme/app_colors.dart';
import 'package:insol8_mobile/theme/app_spacing.dart';
import 'package:insol8_mobile/theme/app_text_styles.dart';
import 'package:insol8_mobile/widgets/auth/auth_motion.dart';

/// Field label above a login field, inset 7 from the field edge.
class LoginFieldLabel extends StatelessWidget {
  const LoginFieldLabel(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 7),
    child: Text(label, style: AppTextStyles.subtitle),
  );
}

class LoginOrDivider extends StatelessWidget {
  const LoginOrDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 18,
      child: Row(
        children: [
          _dividerLine(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Or',
              style: AppTextStyles.body.copyWith(
                fontSize: 12,
                color: AppColors.divider,
              ),
            ),
          ),
          _dividerLine(),
        ],
      ),
    );
  }

  Widget _dividerLine() => const Expanded(
    child: Divider(color: AppColors.divider, thickness: 0.5, height: 0.5),
  );
}

class GoogleSignInButton extends StatelessWidget {
  const GoogleSignInButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      child: SizedBox(
        width: double.infinity,
        height: AppSpacing.buttonHeight,
        child: FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.googleButton,
            foregroundColor: AppColors.background,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radius),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SvgPicture.asset(
                'assets/icons/google_g.svg',
                width: 18,
                height: 18,
                semanticsLabel: 'Google',
              ),
              const SizedBox(width: 10),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Continue with Google',
                    style: AppTextStyles.action.copyWith(
                      color: AppColors.background,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The 15 x 15 rounded checkbox used for "Remember me" and the terms line.
class AuthCheckbox extends StatelessWidget {
  const AuthCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final duration = AuthMotion.of(context, AuthMotion.quick);
    return Semantics(
      checked: value,
      label: semanticLabel,
      child: InkResponse(
        onTap: () => onChanged(!value),
        radius: 16,
        child: AnimatedContainer(
          duration: duration,
          curve: Curves.easeOut,
          width: 15,
          height: 15,
          decoration: BoxDecoration(
            color: value
                ? AppColors.primary
                : AppColors.primary.withValues(alpha: 0),
            borderRadius: BorderRadius.circular(3),
            border: Border.all(
              color: value ? AppColors.primary : AppColors.checkbox,
              width: 1.2,
            ),
          ),
          // The tick is only there while the box is on.
          child: AnimatedScale(
            scale: value ? 1 : 0,
            duration: duration,
            curve: value ? Curves.easeOutBack : Curves.easeIn,
            child: const Icon(Icons.check, size: 11, color: Colors.white),
          ),
        ),
      ),
    );
  }
}
