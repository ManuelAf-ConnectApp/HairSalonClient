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
      appBar: AppBar(title: Text(strings.text('settings'))),
      body: ListView(
        children: [
          _SectionHeader(strings.text('preferences')),
          ListTile(
            leading: const Icon(Icons.location_city_outlined),
            title: Text(strings.text('preferredCity')),
            subtitle: Text(strings.text('cityFallback')),
            onTap: () => _editCity(context),
          ),
          ListTile(
            leading: const Icon(Icons.location_on_outlined),
            title: Text(strings.text('locationPermission')),
            subtitle: Text(strings.text('manageDeviceSettings')),
            onTap: () async {
              final opened = await Geolocator.openAppSettings();
              if (!opened && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(strings.text('openDeviceSettings')),
                ));
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.notifications_none_outlined),
            title: Text(strings.text('notifications')),
            subtitle: Text(strings.text('notAvailableDemo')),
            onTap: () => _showPermissionInfo(
              context,
              title: strings.text('notifications'),
              message: strings.text('notificationInfo'),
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
          _SectionHeader(strings.text('information')),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(strings.text('version')),
            subtitle: const Text('0.1.0+1 demo'),
            onTap: () => showAboutDialog(
              context: context,
              applicationName: 'Hair Salon Client',
              applicationVersion: '0.1.0+1 demo',
              applicationLegalese: strings.text('demoLegal'),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.article_outlined),
            title: Text(strings.text('licenses')),
            onTap: () => showLicensePage(
              context: context,
              applicationName: 'Hair Salon Client',
            ),
          ),
          _SectionHeader(strings.text('account')),
          ListTile(
            leading: const Icon(Icons.logout),
            title: Text(strings.text('signOut')),
            onTap: () => _confirmSignOut(context),
          ),
          ListTile(
            leading: Icon(
              Icons.delete_outline,
              color: Theme.of(context).colorScheme.error,
            ),
            title: Text(
              strings.text('deleteDemoAccount'),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
            subtitle: Text(strings.text('deleteSessionData')),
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
    final strings = AppLocalizations.of(context);
    final repository = context.read<AuthRepository>();
    try {
      final profile = await repository.getProfile();
      if (!context.mounted) return;
      final controller = TextEditingController(text: profile.city);
      final city = await showDialog<String>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(strings.text('preferredCity')),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: InputDecoration(labelText: strings.text('city')),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(strings.text('cancel')),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, controller.text.trim()),
              child: Text(strings.text('save')),
            ),
          ],
        ),
      );
      controller.dispose();
      if (city == null || AuthValidators.requiredName(city) != null) return;
      await repository.updateProfile(profile.copyWith(city: city));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(strings.text('cityUpdated'))),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(strings.text('cityUpdateFailed')),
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
              child: Text(AppLocalizations.of(context).text('understood')),
            ),
          ],
        ),
      );

  Future<void> _confirmSignOut(BuildContext context) async {
    final strings = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(strings.text('signOutQuestion')),
        content: Text(strings.text('signOutInfo')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(strings.text('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(strings.text('signOut')),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<AuthBloc>().signOut();
    }
  }

  Future<void> _confirmDeleteAccount(BuildContext context) async {
    final strings = AppLocalizations.of(context);
    final controller = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Borrar cuenta demo'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(strings.text('deleteAccountInfo')),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                onChanged: (_) => setDialogState(() {}),
                decoration: InputDecoration(
                    labelText: strings.text('deleteConfirmation')),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(strings.text('cancel')),
            ),
            FilledButton(
              onPressed:
                  controller.text == strings.text('deleteConfirmationWord')
                      ? () => Navigator.pop(dialogContext, true)
                      : null,
              child: Text(strings.text('deleteAccount')),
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
