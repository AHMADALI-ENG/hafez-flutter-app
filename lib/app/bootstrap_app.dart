import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/providers/app_reset_provider.dart';
import '../core/providers/database_provider.dart';
import '../core/settings/settings_repository.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/widgets.dart';
import '../features/lock/presentation/lock_controller.dart';
import '../features/onboarding/presentation/onboarding_controller.dart';
import '../l10n/app_localizations.dart';
import 'app.dart';
import 'bootstrap.dart';
import 'recovery_screen.dart';

/// Root widget: opens the encrypted database, then shows the app. If opening
/// fails it shows the recovery screen instead of crashing.
class BootstrapApp extends StatefulWidget {
  const BootstrapApp({
    super.key,
    this.loader = loadBootData,
    this.eraser = eraseLocalData,
  });

  final Future<BootData> Function() loader;
  final Future<void> Function() eraser;

  @override
  State<BootstrapApp> createState() => _BootstrapAppState();
}

class _BootstrapAppState extends State<BootstrapApp> {
  BootData? _data;
  Object? _error;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      final data = await widget.loader();
      if (!mounted) {
        await data.db.close();
        return;
      }
      setState(() {
        _data = data;
        _error = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _data = null;
        _error = error;
      });
    }
  }

  void _retry() {
    setState(() {
      _data = null;
      _error = null;
    });
    unawaited(_load());
  }

  /// Erase everything and boot again as a fresh install.
  Future<void> _erase() async {
    final old = _data;
    setState(() {
      _data = null;
      _error = null;
    });
    await old?.db.close();
    await widget.eraser();
    if (!mounted) return;
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final data = _data;
    if (data != null) {
      return ProviderScope(
        key: ObjectKey(data),
        overrides: [
          databaseProvider.overrideWithValue(data.db),
          themeModeProvider
              .overrideWith(() => ThemeModeController(data.themeMode)),
          onboardingDoneProvider
              .overrideWith(() => OnboardingController(data.onboardingDone)),
          lockControllerProvider
              .overrideWith(() => LockController(data.lockState)),
          appResetProvider.overrideWithValue(_erase),
        ],
        child: const HafizApp(),
      );
    }

    final error = _error;
    return _BootHost(
      child: error == null
          ? const LoadingView()
          : RecoveryScreen(onRetry: _retry, onErase: _erase, error: error),
    );
  }
}

/// Minimal themed shell for the loading and recovery screens (they run before
/// the real app, router and providers exist).
class _BootHost extends StatelessWidget {
  const _BootHost({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    );
  }
}
