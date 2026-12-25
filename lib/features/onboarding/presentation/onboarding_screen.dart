import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import 'onboarding_illustrations.dart';

/// Three-page introduction. Skip and the last button both lead to Welcome.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const int _pageCount = 3;

  final PageController _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _isLast => _index == _pageCount - 1;

  void _openWelcome() => unawaited(context.push<void>(AppRoutes.welcome));

  void _next() {
    if (_isLast) {
      _openWelcome();
      return;
    }
    unawaited(
      _controller.nextPage(
        duration: Motion.surfaceEnter,
        curve: Motion.enterCurve,
      ),
    );
  }

  /// Previous page; from the first page, back to the previous screen.
  void _back() {
    if (_index == 0) {
      context.pop();
      return;
    }
    unawaited(
      _controller.previousPage(
        duration: Motion.surfaceEnter,
        curve: Motion.enterCurve,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Gaps.sm),
              child: Row(
                children: [
                  SizedBox(
                    width: 48,
                    child: (_index > 0 || context.canPop())
                        ? IconButton(
                            onPressed: _back,
                            icon: const Icon(Icons.arrow_back),
                            tooltip: l10n.back,
                          )
                        : null,
                  ),
                  Expanded(
                    child: Text(
                      l10n.onboardingStep(_index + 1, _pageCount),
                      textAlign: TextAlign.center,
                      style: context.text.labelLarge?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: _openWelcome,
                    child: Text(l10n.skip),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView(
                controller: _controller,
                onPageChanged: (i) => setState(() => _index = i),
                children: [
                  _OnboardingPage(
                    illustration: const SubscriptionsIllustration(),
                    title: l10n.onboarding1Title,
                    body: l10n.onboarding1Body,
                  ),
                  _OnboardingPage(
                    illustration: const RenewalIllustration(),
                    title: l10n.onboarding2Title,
                    body: l10n.onboarding2Body,
                  ),
                  _OnboardingPage(
                    illustration: const BudgetIllustration(),
                    title: l10n.onboarding3Title,
                    body: l10n.onboarding3Body,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Gaps.section,
                Gaps.sm,
                Gaps.section,
                Gaps.section,
              ),
              child: Column(
                children: [
                  _PageDots(count: _pageCount, index: _index),
                  const SizedBox(height: Gaps.section),
                  HafizButton(
                    label: _isLast ? l10n.continueToHafiz : l10n.next,
                    icon: Icons.arrow_forward,
                    onPressed: _next,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({
    required this.illustration,
    required this.title,
    required this.body,
  });

  final Widget illustration;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: Gaps.section),
      child: Column(
        children: [
          const SizedBox(height: Gaps.section),
          illustration,
          const SizedBox(height: Gaps.section + Gaps.sm),
          Semantics(
            header: true,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: context.text.headlineLarge,
            ),
          ),
          const SizedBox(height: Gaps.md),
          Text(
            body,
            textAlign: TextAlign.center,
            style: context.text.bodyLarge
                ?.copyWith(color: context.colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _PageDots extends StatelessWidget {
  const _PageDots({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    return ExcludeSemantics(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < count; i++)
            AnimatedContainer(
              duration: Motion.stateChange,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: i == index ? 24 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: i == index ? cs.primary : cs.outlineVariant,
                borderRadius: BorderRadius.circular(Radii.full),
              ),
            ),
        ],
      ),
    );
  }
}
