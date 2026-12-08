import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';
import 'hafiz_button.dart';

/// Centered empty / informational state (design: "empty state" screens).
class EmptyStateView extends StatelessWidget {
  const EmptyStateView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.isError = false,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    final label = actionLabel;
    final action = onAction;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Gaps.section),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ExcludeSemantics(
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: isError ? cs.errorContainer : cs.surfaceContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    size: 32,
                    color: isError ? cs.onErrorContainer : cs.primary,
                  ),
                ),
              ),
              const SizedBox(height: Gaps.lg),
              Semantics(
                header: true,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: context.text.headlineSmall,
                ),
              ),
              const SizedBox(height: Gaps.sm),
              Text(
                message,
                textAlign: TextAlign.center,
                style: context.text.bodyMedium
                    ?.copyWith(color: cs.onSurfaceVariant),
              ),
              if (label != null && action != null) ...[
                const SizedBox(height: Gaps.section),
                HafizButton(label: label, onPressed: action, expand: false),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Spinner with an optional message. Announced to screen readers.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final text = message ?? AppLocalizations.of(context).loading;
    return Center(
      child: Semantics(
        liveRegion: true,
        label: text,
        child: ExcludeSemantics(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: Gaps.lg),
              Text(
                text,
                style: context.text.bodyMedium
                    ?.copyWith(color: context.colors.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Error state with an optional retry button.
class ErrorStateView extends StatelessWidget {
  const ErrorStateView({super.key, this.title, this.message, this.onRetry});

  final String? title;
  final String? message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return EmptyStateView(
      icon: Icons.error_outline_rounded,
      title: title ?? l10n.errorTitle,
      message: message ?? l10n.errorMessage,
      actionLabel: onRetry == null ? null : l10n.retry,
      onAction: onRetry,
      isError: true,
    );
  }
}
