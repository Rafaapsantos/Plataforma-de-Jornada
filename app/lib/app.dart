import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'design_system/design_system.dart';
import 'l10n/app_localizations.dart';
import 'ui/core/view_models/preferences_view_model.dart';

class JornadaApp extends StatelessWidget {
  final GoRouter router;
  final PreferencesViewModel preferences;

  const JornadaApp({
    super.key,
    required this.router,
    required this.preferences,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: preferences,
      builder: (context, _) {
        return MaterialApp.router(
          debugShowCheckedModeBanner: false,
          onGenerateTitle: (context) => AppLocalizations.of(context).appName,
          theme: DsTheme.build(Brightness.light),
          darkTheme: DsTheme.build(Brightness.dark),
          themeMode: preferences.themeMode,
          locale: preferences.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          routerConfig: router,
        );
      },
    );
  }
}
