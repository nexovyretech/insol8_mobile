import 'package:flutter/material.dart';

import 'package:insol8_mobile/theme/app_colors.dart';
import 'package:insol8_mobile/theme/app_text_styles.dart';
import 'package:insol8_mobile/widgets/error_banner.dart';

class SignUpStepHeading extends StatelessWidget {
  const SignUpStepHeading({
    super.key,
    required this.title,
    required this.description,
  });

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTextStyles.title),
        const SizedBox(height: 17),
        Text(description, style: AppTextStyles.body),
      ],
    );
  }
}

class SignUpSignInPrompt extends StatelessWidget {
  const SignUpSignInPrompt({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          'Already have an account? ',
          style: AppTextStyles.body.copyWith(color: const Color(0xFF171310)),
        ),
        TextButton(
          onPressed: onTap,
          style: TextButton.styleFrom(
            minimumSize: Size.zero,
            padding: EdgeInsets.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            foregroundColor: AppColors.primary,
            textStyle: AppTextStyles.body,
          ),
          child: const Text('Sign in'),
        ),
      ],
    );
  }
}

class SignUpMessageBanner extends StatelessWidget {
  const SignUpMessageBanner({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final success =
        message == 'Your account has been verified.' ||
        message == 'A new verification code has been sent.';
    if (!success) return ErrorBanner(message);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: success ? AppColors.field : AppColors.errorSurface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        message,
        style: TextStyle(
          fontSize: 12,
          height: 1.3,
          color: success ? AppColors.body : AppColors.error,
        ),
      ),
    );
  }
}
