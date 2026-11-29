import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';

import '../../../auth/domain/auth_repository.dart';
import '../../../auth/domain/auth_validators.dart';
import '../../../auth/presentation/auth_bloc.dart';
import '../../../../app/theme/preferences_cubits.dart';
import '../../../../l10n/app_localizations.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Ajustes')),
      body: ListView(
        children: [
          const _SectionHeader('Preferencias'),
          ListTile(
            leading: const Icon(Icons.location_city_outlined),
            title: const Text('Ciudad preferida'),
            subtitle: const Text('Usada como alternativa a la ubicación.'),
            onTap: () => _editCity(context),
          ),
          ListTile(
            leading: const Icon(Icons.location_on_outlined),
            title: const Text('Permiso de ubicación'),
            subtitle: const Text('Gestionar en los ajustes del dispositivo.'),
            onTap: () async {
              final opened = await Geolocator.openAppSettings();
              if (!opened && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text(
                      'Abre los ajustes de la aplicación en tu dispositivo.'),
                ));
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.notifications_none_outlined),
            title: const Text('Notificaciones'),
            subtitle: const Text('No disponibles en modo demostración.'),
            onTap: () => _showPermissionInfo(
              context,
              title: 'Notificaciones',
              message:
                  'No hay recordatorios ni notificaciones push configuradas en esta demo.',
            ),
          ),
          ListTile(
            leading: const Icon(Icons.language),
            title: Text(strings.text('language')),
            subtitle: Text(_languageName(context)),
            onTap: () => _selectLanguage(context),
          ),
          ListTile(
            leading: const Icon(Icons.brightness_6_outlined),
            title: Text(strings.text('theme')),
            subtitle: Text(_themeName(context)),
            onTap: () => _selectTheme(context),
          ),
          const _SectionHeader('Información'),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('Versión'),
            subtitle: const Text('0.1.0+1 demo'),
            onTap: () => showAboutDialog(
              context: context,
              applicationName: 'Hair Salon Client',
              applicationVersion: '0.1.0+1 demo',
              applicationLegalese: 'Aplicación de demostración sin backend.',
            ),
          ),
          ListTile(
            leading: const Icon(Icons.article_outlined),
            title: const Text('Licencias de código abierto'),
            onTap: () => showLicensePage(
              context: context,
              applicationName: 'Hair Salon Client',
            ),
          ),
          const _SectionHeader('Cuenta'),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Cerrar sesión'),
            onTap: () => _confirmSignOut(context),
          ),
          ListTile(
            leading: Icon(
              Icons.delete_outline,
              color: Theme.of(context).colorScheme.error,
            ),
            title: Text(
              'Borrar cuenta demo',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
            subtitle: const Text('Elimina los datos guardados en esta sesión.'),
            onTap: () => _confirmDeleteAccount(context),
          ),
        ],
      ),
    );
  }

  String _languageName(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return context.watch<LocaleCubit>().state.languageCode == 'en'
        ? strings.text('english')
        : strings.text('spanish');
  }

  String _themeName(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return switch (context.watch<ThemeModeCubit>().state) {
      ThemeMode.system => strings.text('systemTheme'),
      ThemeMode.light => strings.text('lightTheme'),
      ThemeMode.dark => strings.text('darkTheme'),
    };
  }

  Future<void> _selectLanguage(BuildContext context) async {
    final strings = AppLocalizations.of(context);
    final languageCode = await showDialog<String>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: Text(strings.text('language')),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.pop(dialogContext, 'es'),
            child: Text(strings.text('spanish')),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(dialogContext, 'en'),
            child: Text(strings.text('english')),
          ),
        ],
      ),
    );
    if (languageCode != null && context.mounted) {
      context.read<LocaleCubit>().select(Locale(languageCode));
    }
  }

  Future<void> _selectTheme(BuildContext context) async {
    final strings = AppLocalizations.of(context);
    final mode = await showDialog<ThemeMode>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: Text(strings.text('theme')),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.pop(dialogContext, ThemeMode.system),
            child: Text(strings.text('systemTheme')),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(dialogContext, ThemeMode.light),
            child: Text(strings.text('lightTheme')),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(dialogContext, ThemeMode.dark),
            child: Text(strings.text('darkTheme')),
          ),
        ],
      ),
    );
    if (mode != null && context.mounted) {
      context.read<ThemeModeCubit>().select(mode);
    }
  }

  Future<void> _editCity(BuildContext context) async {
    final repository = context.read<AuthRepository>();
    try {
      final profile = await repository.getProfile();
      if (!context.mounted) return;
      final controller = TextEditingController(text: profile.city);
      final city = await showDialog<String>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Ciudad preferida'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Ciudad'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, controller.text.trim()),
              child: const Text('Guardar'),
            ),
          ],
        ),
      );
      controller.dispose();
      if (city == null || AuthValidators.requiredName(city) != null) return;
      await repository.updateProfile(profile.copyWith(city: city));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ciudad preferida actualizada.')),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No se ha podido actualizar la ciudad preferida.'),
          ),
        );
      }
    }
  }

  void _showPermissionInfo(
    BuildContext context, {
    required String title,
    required String message,
  }) =>
      showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Entendido'),
            ),
          ],
        ),
      );

  Future<void> _confirmSignOut(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('¿Cerrar sesión?'),
        content: const Text('Volverás a la pantalla de acceso.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<AuthBloc>().signOut();
    }
  }

  Future<void> _confirmDeleteAccount(BuildContext context) async {
    final controller = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Borrar cuenta demo'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Solo se borrarán los datos en memoria de esta sesión. No existe una cuenta remota ni copias de seguridad.',
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                onChanged: (_) => setDialogState(() {}),
                decoration: const InputDecoration(
                    labelText: 'Escribe BORRAR para confirmar'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: controller.text == 'BORRAR'
                  ? () => Navigator.pop(dialogContext, true)
                  : null,
              child: const Text('Borrar cuenta'),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
    if (confirmed == true && context.mounted) {
      await context.read<AuthBloc>().deleteAccount();
    }
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
        child: Text(title, style: Theme.of(context).textTheme.titleSmall),
      );
}
