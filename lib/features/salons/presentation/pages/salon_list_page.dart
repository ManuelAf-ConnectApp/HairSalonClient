import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/error/error_message.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../auth/domain/auth_repository.dart';
import '../../domain/models.dart';
import '../../domain/salon_repository.dart';
import '../salon_search_cubit.dart';

class SalonListPage extends StatefulWidget {
  const SalonListPage({super.key});

  @override
  State<SalonListPage> createState() => _SalonListPageState();
}

class _SalonListPageState extends State<SalonListPage> {
  final _city = TextEditingController(text: 'Madrid');
  final _query = TextEditingController();
  late final SalonSearchCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = SalonSearchCubit(context.read<SalonRepository>())..search();
    _restorePreferredCity();
  }

  @override
  void dispose() {
    _city.dispose();
    _query.dispose();
    _cubit.close();
    super.dispose();
  }

  Future<void> _restorePreferredCity() async {
    try {
      final profile = await context.read<AuthRepository>().getProfile();
      if (!mounted || profile.city == _city.text) return;
      _city.text = profile.city;
      _cubit.useCity(profile.city);
    } catch (_) {
      // Manual search remains available when the demo profile cannot be read.
    }
  }

  bool _locating = false;

  Future<void> _useLocation() async {
    if (_locating) return;
    setState(() => _locating = true);
    var message = 'No se pudo obtener la ubicación. Busca por ciudad.';
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        message = 'Activa la ubicación del dispositivo o busca por ciudad.';
      } else {
        var permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
        }
        if (permission == LocationPermission.denied ||
            permission == LocationPermission.deniedForever) {
          message = 'Permiso de ubicación denegado. Puedes buscar por ciudad.';
        } else {
          final position = await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.low,
              timeLimit: Duration(seconds: 15),
            ),
          );
          final madrid = Geolocator.distanceBetween(
              position.latitude, position.longitude, 40.4168, -3.7038);
          final valencia = Geolocator.distanceBetween(
              position.latitude, position.longitude, 39.4699, -0.3763);
          if (madrid < 30000 || valencia < 30000) {
            final city = madrid < valencia ? 'Madrid' : 'Valencia';
            if (!mounted) return;
            _city.text = city;
            _cubit.useCity(city);
            message =
                'Mostrando salones demo de $city. Puedes cambiar la ciudad.';
          } else {
            message = 'La demo solo cubre Madrid y Valencia. Busca por ciudad.';
          }
        }
      }
    } catch (_) {
      // Manual city search remains available on plugin or location failure.
    } finally {
      if (mounted) {
        setState(() => _locating = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      }
    }
  }

  @override
  Widget build(BuildContext context) => BlocProvider.value(
        value: _cubit,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Encuentra tu peluquería'),
            actions: [
              IconButton(
                tooltip: 'Ayuda de búsqueda',
                icon: const Icon(Icons.help_outline),
                onPressed: () => showAboutDialog(
                  context: context,
                  applicationName: 'Hair Salon Client',
                  children: const [
                    Text('Busca por ciudad o por el nombre de una peluquería.'),
                  ],
                ),
              ),
            ],
          ),
          body: BlocBuilder<SalonSearchCubit, SalonSearchState>(
            builder: (context, state) => Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Column(
                    children: [
                      TextField(
                        controller: _city,
                        textInputAction: TextInputAction.next,
                        onChanged: context.read<SalonSearchCubit>().updateCity,
                        decoration: const InputDecoration(
                          labelText: 'Ciudad',
                          prefixIcon: Icon(Icons.location_city_outlined),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _query,
                        textInputAction: TextInputAction.search,
                        onChanged: context.read<SalonSearchCubit>().updateQuery,
                        onSubmitted: (_) =>
                            context.read<SalonSearchCubit>().search(),
                        decoration: const InputDecoration(
                          labelText: 'Buscar por nombre',
                          prefixIcon: Icon(Icons.search),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      ActionChip(
                        avatar: const Icon(Icons.my_location_outlined),
                        label: Text(_locating
                            ? 'Buscando ubicación…'
                            : 'Usar mi ubicación'),
                        onPressed: _locating ? null : _useLocation,
                      ),
                      FilterChip(
                        label: const Text('Con disponibilidad'),
                        selected: state.onlyAvailable,
                        onSelected: context
                            .read<SalonSearchCubit>()
                            .updateOnlyAvailable,
                      ),
                      FilterChip(
                        label: const Text('Ordenar por nombre'),
                        selected: state.sortByName,
                        onSelected:
                            context.read<SalonSearchCubit>().updateSortByName,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(child: _SearchResults(state: state)),
              ],
            ),
          ),
        ),
      );
}

class _SearchResults extends StatelessWidget {
  const _SearchResults({required this.state});

  final SalonSearchState state;

  @override
  Widget build(BuildContext context) => switch (state.status) {
        SalonSearchStatus.initial ||
        SalonSearchStatus.loading =>
          const Center(child: CircularProgressIndicator()),
        SalonSearchStatus.failure => ErrorState(
            message: errorMessage(state.error),
            onRetry: context.read<SalonSearchCubit>().search,
          ),
        SalonSearchStatus.empty => const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'No hay peluquerías que coincidan con tu búsqueda.',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        SalonSearchStatus.success => ListView.separated(
            itemCount: state.salons.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, index) => _SalonCard(
              salon: state.salons[index],
              onTap: () => Navigator.pushNamed(
                context,
                AppRoute.salonDetails,
                arguments: state.salons[index],
              ),
            ),
          ),
      };
}

class _SalonCard extends StatelessWidget {
  const _SalonCard({required this.salon, required this.onTap});

  final Salon salon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
        leading: CircleAvatar(
          child: Icon(
            Icons.content_cut,
            semanticLabel: 'Peluquería ${salon.name}',
          ),
        ),
        title: Text(salon.name),
        subtitle: Text('${salon.city} · ${salon.address}'),
        trailing: Text(
          salon.hasAvailability ? 'Disponible' : 'Sin horarios',
          style: Theme.of(context).textTheme.labelSmall,
        ),
        onTap: onTap,
      );
}
