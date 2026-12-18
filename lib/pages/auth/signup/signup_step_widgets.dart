import 'package:flutter/material.dart';

import 'package:insol8_mobile/constants/legal_documents.dart';
import 'package:insol8_mobile/models/legal_document.dart';
import 'package:insol8_mobile/pages/auth/login_widgets.dart';
import 'package:insol8_mobile/pages/auth/signup/signup_shared_widgets.dart';
import 'package:insol8_mobile/theme/app_colors.dart';
import 'package:insol8_mobile/theme/app_text_styles.dart';
import 'package:insol8_mobile/widgets/auth/auth_password_field.dart';
import 'package:insol8_mobile/widgets/auth/auth_text_field.dart';
import 'package:insol8_mobile/widgets/auth/phone_number_field.dart';
import 'package:insol8_mobile/widgets/auth/verification_code_input.dart';
import 'package:insol8_mobile/widgets/error_banner.dart';
import 'package:insol8_mobile/widgets/password_requirements.dart';
import 'package:insol8_mobile/widgets/resend_code_link.dart';

class SignUpNameStep extends StatefulWidget {
  const SignUpNameStep({
    super.key,
    required this.firstNameController,
    required this.lastNameController,
    required this.validateFirstName,
    required this.validateLastName,
  });

  final TextEditingController firstNameController;
  final TextEditingController lastNameController;
  final FormFieldValidator<String> validateFirstName;
  final FormFieldValidator<String> validateLastName;

  @override
  State<SignUpNameStep> createState() => _SignUpNameStepState();
}

class _SignUpNameStepState extends State<SignUpNameStep> {
  String? _firstNameError;
  String? _lastNameError;

  /// One notice for both fields.
  String? get _error {
    final first = _firstNameError;
    final last = _lastNameError;
    if (first == null || last == null) return first ?? last;
    final bothEmpty =
        widget.firstNameController.text.trim().isEmpty &&
        widget.lastNameController.text.trim().isEmpty;
    return bothEmpty ? 'Enter your first and last name.' : '$first\n$last';
  }

  @override
  Widget build(BuildContext context) {
    final error = _error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SignUpStepHeading(
          title: 'What’s your name?',
          description: 'Add your name so we can identify who you are.',
        ),
        const SizedBox(height: 31),
        AuthTextField(
          controller: widget.firstNameController,
          hintText: 'Enter your first name',
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          validator: widget.validateFirstName,
          onErrorChanged: (error) => setState(() => _firstNameError = error),
        ),
        const SizedBox(height: 9),
        AuthTextField(
          controller: widget.lastNameController,
          hintText: 'Enter your last name',
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          validator: widget.validateLastName,
          onErrorChanged: (error) => setState(() => _lastNameError = error),
        ),
        if (error != null) ...[const SizedBox(height: 8), ErrorBanner(error)],
      ],
    );
  }
}

class SignUpContactStep extends StatelessWidget {
  const SignUpContactStep({
    super.key,
    required this.isEmail,
    required this.emailController,
    required this.mobileController,
    required this.validateEmail,
    required this.validateMobile,
    required this.onToggleMethod,
  });

  final bool isEmail;
  final TextEditingController emailController;
  final TextEditingController mobileController;
  final FormFieldValidator<String> validateEmail;
  final FormFieldValidator<String> validateMobile;
  final VoidCallback onToggleMethod;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SignUpStepHeading(
          title: isEmail ? 'What’s your email?' : 'What’s your mobile?',
          description: isEmail
              ? 'Share your email where we can reach you.'
              : 'Share your mobile number where we can reach you.',
        ),
        const SizedBox(height: 31),
        if (isEmail)
          AuthTextField(
            key: const ValueKey('signup-email-contact'),
            controller: emailController,
            hintText: 'Enter your email',
            keyboardType: TextInputType.emailAddress,
            validator: validateEmail,
            textInputAction: TextInputAction.done,
          )
        else
          PhoneNumberField(
            key: const ValueKey('signup-mobile-contact'),
            controller: mobileController,
            validator: validateMobile,
            blockSmartNetwork: true,
          ),
        const SizedBox(height: 25),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text('Or you can ', style: AppTextStyles.body),
            TextButton(
              onPressed: onToggleMethod,
              style: TextButton.styleFrom(
                minimumSize: Size.zero,
                padding: EdgeInsets.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                foregroundColor: AppColors.primary,
                textStyle: AppTextStyles.body,
              ),
              child: Text(
                isEmail ? 'sign up with mobile number' : 'sign up with email',
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class SignUpPasswordStep extends StatelessWidget {
  const SignUpPasswordStep({
    super.key,
    required this.passwordController,
    required this.confirmPasswordController,
    required this.passwordVisible,
    required this.confirmPasswordVisible,
    required this.onTogglePasswordVisibility,
    required this.onToggleConfirmPasswordVisibility,
    required this.validatePassword,
    required this.validateConfirmPassword,
  });

  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;
  final bool passwordVisible;
  final bool confirmPasswordVisible;
  final VoidCallback onTogglePasswordVisibility;
  final VoidCallback onToggleConfirmPasswordVisibility;
  final FormFieldValidator<String> validatePassword;
  final FormFieldValidator<String> validateConfirmPassword;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SignUpStepHeading(
          title: 'Create a password',
          description:
              'Choose a password that meets all the requirements below.',
        ),
        const SizedBox(height: 31),
        AuthPasswordField(
          controller: passwordController,
          hintText: 'Enter your password',
          visible: passwordVisible,
          onToggleVisibility: onTogglePasswordVisibility,
          textInputAction: TextInputAction.next,
          validator: validatePassword,
        ),
        const SizedBox(height: 14),
        AuthPasswordField(
          controller: confirmPasswordController,
          hintText: 'Confirm your password',
          visible: confirmPasswordVisible,
          onToggleVisibility: onToggleConfirmPasswordVisibility,
          validator: validateConfirmPassword,
        ),
        const SizedBox(height: 12),
        PasswordRequirements(
          controller: passwordController,
          confirmController: confirmPasswordController,
        ),
      ],
    );
  }
}

class SignUpUsernameStep extends StatelessWidget {
  const SignUpUsernameStep({
    super.key,
    required this.usernameController,
    required this.acceptedTerms,
    required this.onTermsChanged,
    required this.onOpenLegalDocument,
    required this.validateUsername,
  });

  final TextEditingController usernameController;
  final bool acceptedTerms;
  final ValueChanged<bool> onTermsChanged;
  final ValueChanged<LegalDocument> onOpenLegalDocument;
  final FormFieldValidator<String> validateUsername;

  @override
  Widget build(BuildContext context) {
    final legalLinkStyle = AppTextStyles.caption.copyWith(
      color: AppColors.primary,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SignUpStepHeading(
          title: 'Create username',
          description:
              'Choose a username. You can update it\nwhenever you like',
        ),
        const SizedBox(height: 31),
        AuthTextField(
          controller: usernameController,
          hintText: 'Enter a username',
          textInputAction: TextInputAction.done,
          validator: validateUsername,
        ),
        const SizedBox(height: 96),
        Row(
          children: [
            AuthCheckbox(
              value: acceptedTerms,
              semanticLabel: 'I agree with the Terms and Conditions',
              onChanged: onTermsChanged,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text.rich(
                TextSpan(
                  style: AppTextStyles.caption.copyWith(color: Colors.black),
                  children: [
                    const TextSpan(text: 'I agree with the '),
                    _legalLink(
                      'Terms and Conditions',
                      legalLinkStyle,
                      () => onOpenLegalDocument(LegalDocuments.terms),
                    ),
                    const TextSpan(text: ' and '),
                    _legalLink(
                      'Privacy Policy',
                      legalLinkStyle,
                      () => onOpenLegalDocument(LegalDocuments.privacy),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  static WidgetSpan _legalLink(
    String label,
    TextStyle style,
    VoidCallback onTap,
  ) => WidgetSpan(
    alignment: PlaceholderAlignment.baseline,
    baseline: TextBaseline.alphabetic,
    child: Semantics(
      link: true,
      child: GestureDetector(
        onTap: onTap,
        child: Text(label, style: style),
      ),
    ),
  );
}

class SignUpVerificationStep extends StatelessWidget {
  const SignUpVerificationStep({
    super.key,
    required this.isEmail,
    required this.codeControllers,
    required this.codeFocusNodes,
    required this.onCodeChanged,
    required this.onResendCode,
  });

  final bool isEmail;
  final List<TextEditingController> codeControllers;
  final List<FocusNode> codeFocusNodes;
  final void Function(int index, String value) onCodeChanged;

  /// Returns whether a new code was sent (starts the next countdown).
  final Future<bool> Function() onResendCode;

  @override
  Widget build(BuildContext context) {
    final description = isEmail
        ? 'Enter the verification code we’ve sent\nto your inbox to verify your account.'
        : 'Enter the verification code we’ve sent\nto your phone to verify your account.';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SignUpStepHeading(
          title: 'Verify your ${isEmail ? 'email' : 'mobile'}',
          description: description,
        ),
        const SizedBox(height: 31),
        VerificationCodeInput(
          controllers: codeControllers,
          focusNodes: codeFocusNodes,
          onChanged: onCodeChanged,
        ),
        const SizedBox(height: 25),
        ResendCodeLink(
          actionLabel: 'Resend it',
          alignment: WrapAlignment.start,
          style: AppTextStyles.body,
          onResend: onResendCode,
        ),
      ],
    );
  }
}
