import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';
import '../theme/app_typography.dart';

/// Page title block used at the top of tab screens (design: headline-lg + subtitle).
class ScreenHeader extends StatelessWidget {
  const ScreenHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.actions = const <Widget>[],
  });

  final String title;
  final String? subtitle;

  /// Shown before the title (e.g. a back arrow).
  final Widget? leading;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final sub = subtitle;
    final lead = leading;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Gaps.pageMargin,
        Gaps.xl,
        Gaps.pageMargin,
        Gaps.md,
      ),
      child: Row(
        children: [
          if (lead != null) lead,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(title, style: context.text.headlineLarge),
                ),
                if (sub != null)
                  Text(
                    sub,
                    style: context.text.bodySmall?.tabular.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          ...actions,
        ],
      ),
    );
  }
}
