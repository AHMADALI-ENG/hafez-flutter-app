import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import 'auth_layout.dart';

class SignInScreen extends StatelessWidget {
  const SignInScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AuthLayout(
      title: l10n.signIn,
      subtitle: l10n.signInSubtitle,
      fields: [
        HafizTextField(
          label: l10n.fieldEmail,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          prefixIcon: Icons.mail_outline,
          enabled: false,
        ),
        HafizTextField(
          label: l10n.fieldPassword,
          sensitive: true,
          prefixIcon: Icons.lock_outline,
          enabled: false,
        ),
      ],
      submitLabel: l10n.signIn,
      switchPrompt: l10n.noAccountPrompt,
      switchLabel: l10n.createAccount,
      onSwitch: () => context.pushReplacement(AppRoutes.createAccount),
    );
  }
}
