import 'package:flutter/material.dart';

import 'package:insol8_mobile/pages/auth/login_widgets.dart';
import 'package:insol8_mobile/routes/app_routes.dart';
import 'package:insol8_mobile/services/auth_repository.dart';
import 'package:insol8_mobile/theme/app_colors.dart';
import 'package:insol8_mobile/theme/app_spacing.dart';
import 'package:insol8_mobile/widgets/auth/auth_password_field.dart';
import 'package:insol8_mobile/widgets/auth/auth_text_field.dart';
import 'package:insol8_mobile/theme/app_text_styles.dart';
import 'package:insol8_mobile/widgets/auth/auth_header.dart';
import 'package:insol8_mobile/widgets/auth/primary_button.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.authRepository});

  final AuthRepository authRepository;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _rememberMe = false;
  bool _passwordVisible = false;
  bool _isSubmitting = false;
  bool _isGoogleSubmitting = false;

  @override
  void initState() {
    super.initState();
    _identifierController.addListener(_handleInputChanged);
    _passwordController.addListener(_handleInputChanged);
  }

  @override
  void dispose() {
    _identifierController
      ..removeListener(_handleInputChanged)
      ..dispose();
    _passwordController
      ..removeListener(_handleInputChanged)
      ..dispose();
    super.dispose();
  }

  void _handleInputChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSubmitting = true);
    try {
      final landing = await widget.authRepository.signIn(
        identifier: _identifierController.text.trim(),
        password: _passwordController.text,
        rememberMe: _rememberMe,
      );
      if (!mounted) return;
      _goTo(landing);
    } on AuthFailure catch (error) {
      if (!mounted) return;
      _showMessage(error.message);
    } on AuthNotConfiguredException {
      if (!mounted) return;
      _showMessage('Sign in is ready once the backend is connected.');
    } catch (_) {
      if (!mounted) return;
      _showMessage(
        'We couldn’t sign you in. Check your details and try again.',
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _requestPasswordReset() {
    Navigator.of(context).pushNamed(AppRoutes.forgotPassword);
  }

  Future<void> _signInWithGoogle() async {
    // A second tap while the browser is open would start a second sign-in.
    if (_isGoogleSubmitting || _isSubmitting) return;
    _isGoogleSubmitting = true;
    try {
      final landing = await widget.authRepository.signInWithGoogle();
      if (!mounted) return;
      _goTo(landing);
    } on AuthFailure catch (error) {
      if (!mounted) return;
      _showMessage(error.message);
    } on AuthNotConfiguredException {
      if (!mounted) return;
      _showMessage('Google sign in is ready once the backend is connected.');
    } catch (_) {
      if (!mounted) return;
      _showMessage('Google sign in failed. Please try again.');
    } finally {
      _isGoogleSubmitting = false;
    }
  }

  /// New accounts (first Google sign-in) go through onboarding; existing
  /// accounts go straight to the dashboard. Auth screens are cleared either way.
  void _goTo(AuthLanding landing) {
    Navigator.of(context).pushNamedAndRemoveUntil(
      landing == AuthLanding.onboarding ? AppRoutes.onboarding : AppRoutes.home,
      (_) => false,
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final canSignIn =
        _identifierController.text.trim().isNotEmpty &&
        _passwordController.text.isNotEmpty;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.authHorizontal(context),
                  0,
                  AppSpacing.authHorizontal(context),
                  AppSpacing.pageVertical,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const AuthHeader(
                      title: 'Welcome Back!',
                      subtitle:
                          'Sign in to continue managing your InSOL8 system.',
                    ),
                    const SizedBox(height: 57),
                    Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const LoginFieldLabel('Email or Mobile Number'),
                          const SizedBox(height: 9),
                          AuthTextField(
                            controller: _identifierController,
                            hintText: 'Enter your username, email or mobile',
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            validator: (value) =>
                                value == null || value.trim().isEmpty
                                ? 'Enter your username, email, or mobile number.'
                                : null,
                          ),
                          const SizedBox(height: 21),
                          const LoginFieldLabel('Password'),
                          const SizedBox(height: 6),
                          AuthPasswordField(
                            controller: _passwordController,
                            hintText: 'Enter your password',
                            visible: _passwordVisible,
                            onToggleVisibility: () => setState(
                              () => _passwordVisible = !_passwordVisible,
                            ),
                            validator: (value) => value == null || value.isEmpty
                                ? 'Enter your password.'
                                : null,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 11),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 7),
                      child: Row(
                        children: [
                          AuthCheckbox(
                            value: _rememberMe,
                            semanticLabel: 'Remember me',
                            onChanged: (value) =>
                                setState(() => _rememberMe = value),
                          ),
                          const SizedBox(width: 7),
                          Expanded(
                            child: GestureDetector(
                              onTap: () =>
                                  setState(() => _rememberMe = !_rememberMe),
                              child: Text(
                                'Remember me',
                                style: AppTextStyles.caption.copyWith(
                                  color: Colors.black,
                                ),
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: _requestPasswordReset,
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.primary,
                              padding: EdgeInsets.zero,
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              textStyle: AppTextStyles.caption,
                            ),
                            child: const Text('Forgot Password'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 31),
                    Row(
                      children: [
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton(
                              onPressed: () =>
                                  Navigator.of(context)
                                      .pushNamed(AppRoutes.signUp),
                              style: TextButton.styleFrom(
                                foregroundColor: Colors.black,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                ),
                                textStyle: AppTextStyles.subtitle,
                              ),
                              child: const Text('Create Account'),
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 132,
                          child: PrimaryButton(
                            label: 'Sign in',
                            onPressed: _submit,
                            isLoading: _isSubmitting,
                            enabled: canSignIn,
                            textStyle: AppTextStyles.action,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    const LoginOrDivider(),
                    const SizedBox(height: 33),
                    GoogleSignInButton(onPressed: _signInWithGoogle),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
