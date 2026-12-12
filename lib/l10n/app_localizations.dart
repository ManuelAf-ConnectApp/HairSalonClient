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
      'preferences': 'Preferencias',
      'preferredCity': 'Ciudad preferida',
      'cityFallback': 'Usada como alternativa a la ubicación.',
      'locationPermission': 'Permiso de ubicación',
      'manageDeviceSettings': 'Gestionar en los ajustes del dispositivo.',
      'openDeviceSettings':
          'Abre los ajustes de la aplicación en tu dispositivo.',
      'notifications': 'Notificaciones',
      'notAvailableDemo': 'No disponibles en modo demostración.',
      'notificationInfo':
          'No hay recordatorios ni notificaciones push configuradas en esta demo.',
      'information': 'Información',
      'version': 'Versión',
      'demoLegal': 'Aplicación de demostración sin backend.',
      'licenses': 'Licencias de código abierto',
      'account': 'Cuenta',
      'signOut': 'Cerrar sesión',
      'deleteDemoAccount': 'Borrar cuenta demo',
      'deleteSessionData': 'Elimina los datos guardados en esta sesión.',
      'city': 'Ciudad',
      'cityUpdated': 'Ciudad preferida actualizada.',
      'cityUpdateFailed': 'No se ha podido actualizar la ciudad preferida.',
      'understood': 'Entendido',
      'signOutQuestion': '¿Cerrar sesión?',
      'signOutInfo': 'Volverás a la pantalla de acceso.',
      'deleteAccountInfo':
          'Solo se borrarán los datos en memoria de esta sesión. No existe una cuenta remota ni copias de seguridad.',
      'deleteConfirmation': 'Escribe BORRAR para confirmar',
      'deleteConfirmationWord': 'BORRAR',
      'deleteAccount': 'Borrar cuenta',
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
      'preferences': 'Preferences',
      'preferredCity': 'Preferred city',
      'cityFallback': 'Used as an alternative to your location.',
      'locationPermission': 'Location permission',
      'manageDeviceSettings': 'Manage in your device settings.',
      'openDeviceSettings': 'Open the app settings on your device.',
      'notifications': 'Notifications',
      'notAvailableDemo': 'Not available in demo mode.',
      'notificationInfo':
          'No reminders or push notifications are configured in this demo.',
      'information': 'Information',
      'version': 'Version',
      'demoLegal': 'Demo application without a backend.',
      'licenses': 'Open source licenses',
      'account': 'Account',
      'signOut': 'Sign out',
      'deleteDemoAccount': 'Delete demo account',
      'deleteSessionData': 'Deletes the data stored in this session.',
      'city': 'City',
      'cityUpdated': 'Preferred city updated.',
      'cityUpdateFailed': 'Could not update your preferred city.',
      'understood': 'OK',
      'signOutQuestion': 'Sign out?',
      'signOutInfo': 'You will return to the sign-in screen.',
      'deleteAccountInfo':
          'Only the data held in memory for this session will be deleted. There is no remote account or backup.',
      'deleteConfirmation': 'Type DELETE to confirm',
      'deleteConfirmationWord': 'DELETE',
      'deleteAccount': 'Delete account',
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
