import 'package:card_game/core/router/app_route.dart';
import 'package:card_game/core/theme/app_colors.dart';
import 'package:card_game/core/theme/app_spacing.dart';
import 'package:card_game/features/authentication/presentation/widgets/google_sign_in_button.dart'
    if (dart.library.js_interop) 'google_sign_in_web_button.dart'
    if (dart.library.io) 'google_sign_in_mobile_button.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

class AuthenticationForm extends StatefulWidget {
  const AuthenticationForm({super.key, required this.onGoogleSignIn});
  final Future<void> Function() onGoogleSignIn;

  @override
  State<AuthenticationForm> createState() => _AuthenticationFormState();
}

class _AuthenticationFormState extends State<AuthenticationForm> {
  late final TapGestureRecognizer _termsRecognizer;
  late final TapGestureRecognizer _privacyRecognizer;

  @override
  void initState() {
    super.initState();
    _termsRecognizer = TapGestureRecognizer()
      ..onTap = () {
        AppRoute.terms.go();
      };
    _privacyRecognizer = TapGestureRecognizer()
      ..onTap = () {
        AppRoute.privacy.go();
      };
  }

  @override
  void dispose() {
    _termsRecognizer.dispose();
    _privacyRecognizer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'WELCOME TO THE TABLE',
          style: Theme.of(context).textTheme.labelMedium,
        ),

        const SizedBox(height: AppSpacing.sm),

        Text(
          'Play with friends',
          style: Theme.of(context).textTheme.headlineLarge,
        ),

        const SizedBox(height: AppSpacing.sm),

        Text(
          'Join multiplayer rooms and continue your games anytime.',
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(color: AppColors.textSecondary),
        ),

        const SizedBox(height: AppSpacing.xxl),

        getGoogleSignInButton(onPressed: widget.onGoogleSignIn),

        const SizedBox(height: AppSpacing.lg),
        RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'By continuing you agree to the ',
            style: const TextStyle(color: AppColors.textMuted),
            children: [
              TextSpan(
                text: 'Terms',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  decoration: TextDecoration.underline,
                ),
                recognizer: _termsRecognizer,
              ),
              const TextSpan(
                text: ' & ',
                style: TextStyle(color: AppColors.textMuted),
              ),
              TextSpan(
                text: 'Privacy Policy.',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  decoration: TextDecoration.underline,
                ),
                recognizer: _privacyRecognizer,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
