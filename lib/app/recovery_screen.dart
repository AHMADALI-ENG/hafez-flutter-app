import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';

import '../core/theme/app_spacing.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/widgets.dart';
import '../l10n/app_localizations.dart';

/// Shown instead of crashing when the encrypted database cannot be opened.
class RecoveryScreen extends StatelessWidget {
  const RecoveryScreen({
    super.key,
    required this.onRetry,
    required this.onErase,
    this.error,
  });

  final VoidCallback onRetry;
  final Future<void> Function() onErase;
  final Object? error;

  Future<void> _confirmErase(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showHafizConfirmDialog(
      context,
      title: l10n.eraseConfirmTitle,
      message: l10n.eraseConfirmMessage,
      confirmLabel: l10n.erase,
      cancelLabel: l10n.cancel,
      destructive: true,
    );
    if (confirmed) await onErase();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cs = context.colors;
    final details = error;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(Gaps.section),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ExcludeSemantics(
                    child: Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: cs.errorContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.lock_reset,
                        size: 32,
                        color: cs.onErrorContainer,
                      ),
                    ),
                  ),
                  const SizedBox(height: Gaps.lg),
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.recoveryTitle,
                      textAlign: TextAlign.center,
                      style: context.text.headlineMedium,
                    ),
                  ),
                  const SizedBox(height: Gaps.sm),
                  Text(
                    l10n.recoveryMessage,
                    textAlign: TextAlign.center,
                    style: context.text.bodyMedium
                        ?.copyWith(color: cs.onSurfaceVariant),
                  ),
                  if (kDebugMode && details != null) ...[
                    const SizedBox(height: Gaps.md),
                    SelectableText(
                      '$details',
                      style: context.text.bodySmall
                          ?.copyWith(color: cs.error),
                    ),
                  ],
                  const SizedBox(height: Gaps.section),
                  HafizButton(label: l10n.tryAgain, onPressed: onRetry),
                  const SizedBox(height: Gaps.sm),
                  HafizButton(
                    label: l10n.eraseLocalData,
                    variant: HafizButtonVariant.outline,
                    onPressed: () => _confirmErase(context),
                  ),
                  const SizedBox(height: Gaps.lg),
                  Text(
                    l10n.restoreBackupSoon,
                    textAlign: TextAlign.center,
                    style: context.text.bodySmall
                        ?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
