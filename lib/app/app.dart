import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/providers/database_provider.dart';
import '../l10n/app_localizations.dart';

/// Placeholder shell. Theme, router and screens arrive in the next steps.
class HafizApp extends StatelessWidget {
  const HafizApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (c) => AppLocalizations.of(c).appName,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: const _DbSmokeScreen(),
    );
  }
}

class _DbSmokeScreen extends ConsumerWidget {
  const _DbSmokeScreen();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final db = ref.watch(databaseProvider);
    return Scaffold(
      body: Center(
        child: FutureBuilder<int>(
          future: db.select(db.categories).get().then((r) => r.length),
          builder: (context, snap) => Text(
            snap.hasData
                ? '${AppLocalizations.of(context).dbReady} (${snap.data} categories)'
                : '...',
          ),
        ),
      ),
    );
  }
}
