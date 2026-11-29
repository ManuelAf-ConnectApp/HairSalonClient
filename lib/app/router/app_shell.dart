import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/bookings/presentation/pages/my_bookings_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/salons/presentation/pages/salon_list_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../l10n/app_localizations.dart';
import 'app_shell_cubit.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  @override
  Widget build(BuildContext context) => BlocBuilder<AppShellCubit, int>(
        builder: (context, index) {
          final pages = [
            const SalonListPage(),
            MyBookingsPage(
              onBrowseSalons: () => context.read<AppShellCubit>().select(0),
            ),
            const ProfilePage(),
            const SettingsPage(),
          ];
          return Scaffold(
            body: IndexedStack(index: index, children: pages),
            bottomNavigationBar: NavigationBar(
              selectedIndex: index,
              onDestinationSelected: context.read<AppShellCubit>().select,
              destinations: [
                NavigationDestination(
                  icon: const Icon(Icons.storefront_outlined),
                  label: AppLocalizations.of(context).text('home'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.calendar_month_outlined),
                  label: AppLocalizations.of(context).text('bookings'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.person_outline),
                  label: AppLocalizations.of(context).text('profile'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.settings_outlined),
                  label: AppLocalizations.of(context).text('settings'),
                ),
              ],
            ),
          );
        },
      );
}
