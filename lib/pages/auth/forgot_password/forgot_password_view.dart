import 'package:flutter/material.dart';

import 'package:insol8_mobile/theme/app_colors.dart';
import 'package:insol8_mobile/theme/app_spacing.dart';
import 'package:insol8_mobile/theme/app_text_styles.dart';
import 'package:insol8_mobile/widgets/auth/auth_password_field.dart';
import 'package:insol8_mobile/widgets/auth/auth_text_field.dart';
import 'package:insol8_mobile/widgets/auth/auth_header.dart';
import 'package:insol8_mobile/widgets/auth/auth_motion.dart';
import 'package:insol8_mobile/widgets/auth/phone_number_field.dart';
import 'package:insol8_mobile/widgets/auth/primary_button.dart';
import 'package:insol8_mobile/widgets/auth/verification_code_input.dart';
import 'package:insol8_mobile/widgets/error_banner.dart';
import 'package:insol8_mobile/widgets/password_requirements.dart';
import 'package:insol8_mobile/widgets/resend_code_link.dart';

class ForgotPasswordView extends StatelessWidget {
  const ForgotPasswordView({
    super.key,
    required this.identifierController,
    required this.codeControllers,
    required this.codeFocusNodes,
    required this.passwordController,
    required this.confirmPasswordController,
    required this.isEmail,
    required this.isCodeStep,
    required this.isNewPasswordStep,
    required this.isSubmitting,
    required this.passwordVisible,
    required this.confirmPasswordVisible,
    required this.description,
    required this.isIdentifierValid,
    required this.hasCompleteCode,
    required this.canSetPassword,
    this.passwordError,
    required this.onBack,
    required this.onToggleEmail,
    required this.onCodeChanged,
    required this.onResendCode,
    required this.onTogglePasswordVisibility,
    required this.onToggleConfirmPasswordVisibility,
    required this.onSendCode,
    required this.onVerifyCode,
    required this.onSetNewPassword,
    required this.onContactSupport,
  });

  final TextEditingController identifierController;
  final List<TextEditingController> codeControllers;
  final List<FocusNode> codeFocusNodes;
  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;
  final bool isEmail;
  final bool isCodeStep;
  final bool isNewPasswordStep;
  final bool isSubmitting;
  final bool passwordVisible;
  final bool confirmPasswordVisible;
  final String description;
  final bool isIdentifierValid;
  final bool hasCompleteCode;
  final bool canSetPassword;

  /// Shown under the new-password fields, e.g. "Passwords do not match."
  final String? passwordError;
  final VoidCallback onBack;
  final VoidCallback onToggleEmail;
  final void Function(int index, String value) onCodeChanged;

  /// Returns whether a new code was sent (starts the next countdown).
  final Future<bool> Function() onResendCode;
  final VoidCallback onTogglePasswordVisibility;
  final VoidCallback onToggleConfirmPasswordVisibility;
  final VoidCallback onSendCode;
  final VoidCallback onVerifyCode;
  final VoidCallback onSetNewPassword;
  final VoidCallback onContactSupport;

  int get _step => isNewPasswordStep
      ? 2
      : isCodeStep
      ? 1
      : 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.fromLTRB(
            AppSpacing.authHorizontal(context),
            0,
            AppSpacing.authHorizontal(context),
            AppSpacing.pageVertical,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AuthHeader(
                title: isNewPasswordStep
                    ? 'New Password'
                    : isCodeStep
                    ? 'Verify your ${isEmail ? 'email' : 'mobile'}'
                    : 'Forgot Password',
                subtitle: description,
                step: _step,
                variant: isEmail,
                onBack: onBack,
              ),
              const SizedBox(height: 66),
              // Keeps the button where Figma puts it however short the step.
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 196),
                child: StepTransition(
                  step: _step,
                  variant: isEmail,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (isCodeStep) ...[
                        VerificationCodeInput(
                          controllers: codeControllers,
                          focusNodes: codeFocusNodes,
                          onChanged: onCodeChanged,
                        ),
                        const SizedBox(height: 14),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: ResendCodeLink(
                            prefix: 'Didn’t receive the code? ',
                            actionLabel: 'Resend',
                            alignment: WrapAlignment.start,
                            style: AppTextStyles.body,
                            onResend: onResendCode,
                          ),
                        ),
                      ] else if (isNewPasswordStep) ...[
                        AuthPasswordField(
                          controller: passwordController,
                          hintText: 'Enter your password',
                          visible: passwordVisible,
                          onToggleVisibility: onTogglePasswordVisibility,
                          textInputAction: TextInputAction.next,
                        ),
                        const SizedBox(height: 14),
                        AuthPasswordField(
                          controller: confirmPasswordController,
                          hintText: 'Confirm your password',
                          visible: confirmPasswordVisible,
                          onToggleVisibility: onToggleConfirmPasswordVisibility,
                        ),
                        const SizedBox(height: 12),
                        PasswordRequirements(
                          controller: passwordController,
                          confirmController: confirmPasswordController,
                        ),
                        if (passwordError != null) ...[
                          const SizedBox(height: 8),
                          ErrorBanner(passwordError!),
                        ],
                      ] else ...[
                        if (isEmail)
                          AuthTextField(
                            controller: identifierController,
                            hintText: 'Enter your email',
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.done,
                          )
                        else
                          PhoneNumberField(
                            controller: identifierController,
                            hintText: '900 000 0000',
                            validator: (_) => null,
                            blockSmartNetwork: true,
                          ),
                        const SizedBox(height: 14),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Want to use your ${isEmail ? 'mobile number' : 'email address'} instead?',
                                style: AppTextStyles.body,
                              ),
                              GestureDetector(
                                onTap: onToggleEmail,
                                child: Text(
                                  'Use ${isEmail ? 'mobile number' : 'email address'}',
                                  style: AppTextStyles.body.copyWith(
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              PrimaryButton(
                label: isNewPasswordStep
                    ? 'Set New Password'
                    : isCodeStep
                    ? 'Verify'
                    : 'Send Code',
                onPressed: isNewPasswordStep
                    ? onSetNewPassword
                    : isCodeStep
                    ? onVerifyCode
                    : onSendCode,
                enabled: isNewPasswordStep
                    ? canSetPassword
                    : isCodeStep
                    ? hasCompleteCode
                    : isIdentifierValid,
                isLoading: isSubmitting,
              ),
              const SizedBox(height: 39),
              AuthNeedHelpFooter(onContactSupport: onContactSupport),
            ],
          ),
        ),
      ),
    );
  }
}
