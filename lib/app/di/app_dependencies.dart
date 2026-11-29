import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/auth/data/mock_auth_repository.dart';
import '../../features/auth/domain/auth_repository.dart';
import '../../features/auth/presentation/auth_bloc.dart';
import '../../features/bookings/data/mock_booking_repository.dart';
import '../../features/bookings/domain/booking_repository.dart';
import '../../features/salons/data/mock_salon_repository.dart';
import '../../features/salons/domain/salon_repository.dart';
import '../router/app_shell_cubit.dart';
import '../theme/preferences_cubits.dart';

/// The single composition root for replaceable infrastructure adapters.
class AppDependencies extends StatelessWidget {
  const AppDependencies({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>(create: (_) => MockAuthRepository()),
        RepositoryProvider<SalonRepository>(
            create: (_) => MockSalonRepository()),
        RepositoryProvider<MockBookingRepository>(
          create: (context) => MockBookingRepository(
            salonRepository: context.read<SalonRepository>(),
          ),
        ),
        RepositoryProvider<BookingRepository>(
          create: (context) => context.read<MockBookingRepository>(),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => AuthBloc(context.read<AuthRepository>(),
                onSessionEnded:
                    context.read<MockBookingRepository>().clearSession)
              ..restore(),
          ),
          BlocProvider(create: (_) => AppShellCubit()),
          BlocProvider(create: (_) => LocaleCubit()),
          BlocProvider(create: (_) => ThemeModeCubit()),
        ],
        child: child,
      ),
    );
  }
}
