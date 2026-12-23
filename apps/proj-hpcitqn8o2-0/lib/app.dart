import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'l10n.dart';
import 'screens/home_screen.dart';
import 'state/app_settings.dart';
import 'state/counter_store.dart';
import 'theme.dart';

class DayCounterApp extends StatelessWidget {
  const DayCounterApp({
    super.key,
    required this.store,
    required this.settings,
  });

  final CounterStore store;
  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          onGenerateTitle: (appContext) => L10n.of(appContext).appTitle,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: ThemeMode.system,
          locale: settings.locale,
          supportedLocales: L10n.supportedLocales,
          localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          localeResolutionCallback: (locale, supportedLocales) {
            if (locale?.languageCode == 'ar') {
              return const Locale('ar');
            }
            return const Locale('en');
          },
          home: HomeScreen(store: store, settings: settings),
        );
      },
    );
  }
}
