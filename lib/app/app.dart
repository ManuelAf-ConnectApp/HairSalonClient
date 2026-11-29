import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'di/app_dependencies.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';
import 'theme/preferences_cubits.dart';
import '../l10n/app_localizations.dart';

class HairSalonClientApp extends StatelessWidget {
  const HairSalonClientApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AppDependencies(
      child: BlocBuilder<ThemeModeCubit, ThemeMode>(
        builder: (context, themeMode) => BlocBuilder<LocaleCubit, Locale>(
          builder: (context, locale) => MaterialApp(
            debugShowCheckedModeBanner: false,
            locale: locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: themeMode,
            onGenerateRoute: AppRouter.onGenerateRoute,
            home: const AppRouter(),
          ),
        ),
      ),
    );
  }
}
