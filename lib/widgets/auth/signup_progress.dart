import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:insol8_mobile/theme/app_colors.dart';
import 'package:insol8_mobile/theme/app_text_styles.dart';
import 'package:insol8_mobile/widgets/auth/auth_motion.dart';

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
              child: Padding(
                padding: const EdgeInsets.only(
                  top: (_dot - 3) / 2,
                  left: _barGap,
                  right: _barGap,
                ),
                child: _ProgressBar(filled: index < activeStep),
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
    // 0 is not reached yet, 1 is reached. The first part of the time is left
    // for the bar before this step to fill.
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: active ? 1 : 0),
      duration: AuthMotion.of(context, const Duration(milliseconds: 620)),
      curve: const Interval(0.3, 1, curve: Curves.easeOut),
      builder: (context, t, _) {
        // Rises and falls once on the way between the two states.
        final pop = math.sin(math.pi * t);
        return SizedBox(
          width: SignupProgress._dot,
          child: Column(
            children: [
              CustomPaint(
                painter: _RipplePainter(active ? t : 0),
                child: Transform.scale(
                  scale: 1 + 0.12 * pop,
                  child: Container(
                    width: SignupProgress._dot,
                    height: SignupProgress._dot,
                    decoration: BoxDecoration(
                      color: Color.lerp(
                        AppColors.inactive,
                        AppColors.primary,
                        t,
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: Transform.rotate(
                      angle: -0.3 * pop,
                      child: Transform.scale(
                        scale: 1 + 0.2 * pop,
                        child: Icon(
                          icon,
                          size: 18,
                          color: Color.lerp(
                            AppColors.inactiveIcon,
                            Colors.white,
                            t,
                          ),
                        ),
                      ),
                    ),
                  ),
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
                      color: Color.lerp(
                        AppColors.inactiveLabel,
                        AppColors.primary,
                        t,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// The line between two steps; the orange part grows from the left.
class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.filled});

  final bool filled;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(8),
    child: ColoredBox(
      color: AppColors.inactive,
      child: SizedBox(
        height: 3,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: filled ? 1 : 0),
          duration: AuthMotion.of(context, const Duration(milliseconds: 320)),
          curve: Curves.easeInOut,
          builder: (context, t, _) => FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: t,
            child: const ColoredBox(color: AppColors.primary),
          ),
        ),
      ),
    ),
  );
}

/// A ring that spreads out of a step's dot and fades as it is reached.
class _RipplePainter extends CustomPainter {
  const _RipplePainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;
    canvas.drawCircle(
      size.center(Offset.zero),
      size.width / 2 + 10 * t,
      Paint()..color = AppColors.primary.withValues(alpha: 0.28 * (1 - t)),
    );
  }

  @override
  bool shouldRepaint(_RipplePainter oldDelegate) => oldDelegate.t != t;
}
