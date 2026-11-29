import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

class AppLocalizations {
  const AppLocalizations(this.locale);

  final Locale locale;

  static const supportedLocales = [Locale('es'), Locale('en')];

  static AppLocalizations of(BuildContext context) =>
      Localizations.of<AppLocalizations>(context, AppLocalizations)!;

  String text(String key) =>
      _strings[locale.languageCode]?[key] ?? _strings['es']![key] ?? key;

  static const delegate = _AppLocalizationsDelegate();

  static const _strings = {
    'es': {
      'appName': 'Hair Salon Client',
      'home': 'Inicio',
      'bookings': 'Reservas',
      'profile': 'Perfil',
      'settings': 'Ajustes',
      'loginHeadline': 'Tu próxima cita empieza aquí',
      'email': 'Email',
      'password': 'Contraseña',
      'showPassword': 'Mostrar contraseña',
      'hidePassword': 'Ocultar contraseña',
      'signIn': 'Iniciar sesión',
      'register': 'Registrarse',
      'forgotPassword': '¿Olvidaste tu contraseña?',
      'language': 'Idioma',
      'spanish': 'Español',
      'english': 'English',
      'theme': 'Tema',
      'systemTheme': 'Sistema',
      'lightTheme': 'Claro',
      'darkTheme': 'Oscuro',
      'cancel': 'Cancelar',
      'save': 'Guardar',
    },
    'en': {
      'appName': 'Hair Salon Client',
      'home': 'Home',
      'bookings': 'Bookings',
      'profile': 'Profile',
      'settings': 'Settings',
      'loginHeadline': 'Your next appointment starts here',
      'email': 'Email',
      'password': 'Password',
      'showPassword': 'Show password',
      'hidePassword': 'Hide password',
      'signIn': 'Sign in',
      'register': 'Register',
      'forgotPassword': 'Forgot your password?',
      'language': 'Language',
      'spanish': 'Spanish',
      'english': 'English',
      'theme': 'Theme',
      'systemTheme': 'System',
      'lightTheme': 'Light',
      'darkTheme': 'Dark',
      'cancel': 'Cancel',
      'save': 'Save',
    },
  };
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => AppLocalizations.supportedLocales
      .any((supported) => supported.languageCode == locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) =>
      SynchronousFuture(AppLocalizations(locale));

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
