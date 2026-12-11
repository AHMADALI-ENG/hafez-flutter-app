import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import 'auth_layout.dart';

class CreateAccountScreen extends StatelessWidget {
  const CreateAccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AuthLayout(
      title: l10n.createAccount,
      subtitle: l10n.createAccountSubtitle,
      fields: [
        HafizTextField(
          label: l10n.fieldFullName,
          autofillHints: const [AutofillHints.name],
          prefixIcon: Icons.person_outline,
          enabled: false,
        ),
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
      submitLabel: l10n.createAccount,
      switchPrompt: l10n.haveAccountPrompt,
      switchLabel: l10n.signIn,
      onSwitch: () => context.pushReplacement(AppRoutes.signIn),
    );
  }
}
