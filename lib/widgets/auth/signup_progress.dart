import 'package:flutter/material.dart';

import 'package:insol8_mobile/theme/app_colors.dart';
import 'package:insol8_mobile/theme/app_text_styles.dart';

/// The four-step sign-up tracker: Name, Register, Password, Username.
class SignupProgress extends StatelessWidget {
  const SignupProgress({super.key, required this.activeStep});

  final int activeStep;

  static const _labels = ['Name', 'Register', 'Password', 'Username'];
  static const _icons = [
    Icons.person,
    Icons.assignment,
    Icons.password,
    Icons.badge,
  ];

  static const _dot = 35.0;
  static const _bar = 35.0;
  static const _barGap = 5.0;

  @override
  Widget build(BuildContext context) {
    final row = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var index = 0; index < _labels.length; index++) ...[
          _ProgressItem(
            label: _labels[index],
            icon: _icons[index],
            active: index <= activeStep,
          ),
          if (index < _labels.length - 1)
            Expanded(
              child: Container(
                height: 3,
                margin: const EdgeInsets.only(
                  top: (_dot - 3) / 2,
                  left: _barGap,
                  right: _barGap,
                ),
                decoration: BoxDecoration(
                  color: index < activeStep
                      ? AppColors.primary
                      : AppColors.inactive,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
        ],
      ],
    );
    // Figma size at most; the bars shrink on narrow phones.
    return ConstrainedBox(
      constraints: const BoxConstraints(
        maxWidth: 4 * _dot + 3 * (_bar + 2 * _barGap),
      ),
      child: row,
    );
  }
}

class _ProgressItem extends StatelessWidget {
  const _ProgressItem({
    required this.label,
    required this.icon,
    required this.active,
  });

  final String label;
  final IconData icon;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: SignupProgress._dot,
      child: Column(
        children: [
          Container(
            width: SignupProgress._dot,
            height: SignupProgress._dot,
            decoration: BoxDecoration(
              color: active ? AppColors.primary : AppColors.inactive,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 18,
              color: active ? Colors.white : AppColors.inactiveIcon,
            ),
          ),
          const SizedBox(height: 9),
          // Labels are wider than the dot, so let them overflow sideways.
          SizedBox(
            height: 12,
            child: OverflowBox(
              maxWidth: 80,
              child: Text(
                label,
                maxLines: 1,
                textAlign: TextAlign.center,
                style: AppTextStyles.caption.copyWith(
                  color: active ? AppColors.primary : AppColors.inactiveLabel,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
