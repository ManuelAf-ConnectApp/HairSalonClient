import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/auth/presentation/auth_bloc.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/password_reset_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/auth/presentation/pages/startup_error_page.dart';
import '../../features/bookings/presentation/pages/booking_page.dart';
import '../../features/salons/domain/models.dart';
import '../../features/salons/presentation/pages/salon_detail_page.dart';
import 'app_shell.dart';

abstract final class AppRoute {
  static const register = '/register';
  static const passwordReset = '/password-reset';
  static const salonDetails = '/salon-details';
  static const booking = '/booking';
}

/// Auth-aware entry point and named route factory.
class AppRouter extends StatelessWidget {
  const AppRouter({super.key});

  static Route<void> onGenerateRoute(RouteSettings settings) {
    final requiresAuthentication = settings.name != AppRoute.register &&
        settings.name != AppRoute.passwordReset;
    final child = switch (settings.name) {
      AppRoute.register => const RegisterPage(),
      AppRoute.passwordReset => const PasswordResetPage(),
      AppRoute.salonDetails when settings.arguments is Salon => SalonDetailPage(
          salon: settings.arguments! as Salon,
        ),
      AppRoute.booking when settings.arguments is BookingRouteArguments =>
        BookingPage(
          salon: (settings.arguments! as BookingRouteArguments).salon,
          service: (settings.arguments! as BookingRouteArguments).service,
        ),
      _ => const _UnknownRoutePage(),
    };
    return MaterialPageRoute<void>(
      builder: (_) =>
          requiresAuthentication ? _RouteGuard(child: child) : child,
    );
  }

  @override
  Widget build(BuildContext context) => BlocListener<AuthBloc, AuthState>(
        listenWhen: (_, state) => state is AuthError,
        listener: (context, state) =>
            ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text((state as AuthError).message)),
        ),
        child: BlocBuilder<AuthBloc, AuthState>(
          builder: (_, state) {
            if (state is AuthLoading) {
              return const SplashPage();
            }
            if (state is AuthRestoreFailure) {
              return StartupErrorPage(message: state.message);
            }
            return state is Authenticated
                ? const AppShell()
                : const LoginPage();
          },
        ),
      );
}

class _RouteGuard extends StatelessWidget {
  const _RouteGuard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => BlocBuilder<AuthBloc, AuthState>(
        builder: (_, state) {
          if (state is AuthLoading) {
            return const SplashPage();
          }
          return state is Authenticated ? child : const LoginPage();
        },
      );
}

class _UnknownRoutePage extends StatelessWidget {
  const _UnknownRoutePage();

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Página no encontrada')),
        body: Center(
          child: FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Volver'),
          ),
        ),
      );
}
