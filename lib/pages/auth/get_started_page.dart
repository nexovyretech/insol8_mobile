import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:insol8_mobile/routes/app_routes.dart';
import 'package:insol8_mobile/theme/app_colors.dart';
import 'package:insol8_mobile/theme/app_spacing.dart';
import 'package:insol8_mobile/theme/app_text_styles.dart';
import 'package:insol8_mobile/widgets/auth/auth_motion.dart';

class GetStartedPage extends StatelessWidget {
  const GetStartedPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Figma: a 293px #F9B18A circle blurred by 200 behind the buttons.
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0, 0.95),
                  radius: 0.95,
                  colors: [
                    Color(0xC7F9B18A),
                    Color(0x55F9B18A),
                    Color(0x00F9B18A),
                  ],
                  stops: [0, 0.45, 1],
                ),
              ),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: IntrinsicHeight(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(40, 24, 40, 44),
                        child: Column(
                          children: [
                            const Spacer(flex: 5),
                            EntranceFade(
                              fromScale: 0.92,
                              child: SvgPicture.asset(
                                'assets/logo/getstarted_logo.svg',
                                width: 193,
                                fit: BoxFit.contain,
                                semanticsLabel: 'inSOL8',
                              ),
                            ),
                            const Spacer(flex: 4),
                            EntranceFade(
                              order: 1,
                              child: Text(
                                'A Smarter Way to Dry',
                                textAlign: TextAlign.center,
                                style: AppTextStyles.title,
                              ),
                            ),
                            const SizedBox(height: 14),
                            EntranceFade(
                              order: 2,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 13,
                                ),
                                child: Text(
                                  'Manage your drying system with stored solar '
                                  'heat, real-time monitoring, and better energy '
                                  'control.',
                                  textAlign: TextAlign.center,
                                  style: AppTextStyles.subtitle,
                                ),
                              ),
                            ),
                            const SizedBox(height: 26),
                            EntranceFade(
                              order: 3,
                              child: _WelcomeActionButton(
                                label: 'Create Account',
                                onPressed: () =>
                                    Navigator.of(context)
                                        .pushNamed(AppRoutes.signUp),
                                gradient: const [
                                  AppColors.primary,
                                  AppColors.primaryDeep,
                                ],
                                foregroundColor: AppColors.background,
                              ),
                            ),
                            const SizedBox(height: 20),
                            EntranceFade(
                              order: 4,
                              child: _WelcomeActionButton(
                                label: 'Sign In',
                                foregroundColor: AppColors.ink,
                                backgroundColor: AppColors.background,
                                onPressed: () =>
                                    Navigator.of(context)
                                        .pushNamed(AppRoutes.login),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _WelcomeActionButton extends StatelessWidget {
  const _WelcomeActionButton({
    required this.label,
    required this.onPressed,
    this.gradient,
    this.backgroundColor,
    this.foregroundColor = Colors.white,
  });

  final String label;
  final VoidCallback onPressed;
  final List<Color>? gradient;
  final Color? backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      child: SizedBox(
        width: double.infinity,
        height: AppSpacing.buttonHeight,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: backgroundColor,
            gradient: gradient == null
                ? null
                : LinearGradient(colors: gradient!),
            borderRadius: BorderRadius.circular(AppSpacing.radius),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: onPressed,
              child: Center(
                child: Text(
                  label,
                  style: AppTextStyles.action.copyWith(color: foregroundColor),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
