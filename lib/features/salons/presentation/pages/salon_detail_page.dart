import 'package:flutter/material.dart';

import '../../../../app/router/app_router.dart';
import '../../domain/models.dart';

class SalonDetailPage extends StatelessWidget {
  const SalonDetailPage({super.key, required this.salon});

  final Salon salon;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(salon.name)),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Semantics(
              image: true,
              label: 'Imagen de muestra de ${salon.name}',
              child: Container(
                height: 160,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Center(child: Icon(Icons.content_cut, size: 56)),
              ),
            ),
            const SizedBox(height: 16),
            Text(salon.name, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(salon.description),
            const SizedBox(height: 16),
            const _SectionTitle('Información'),
            ListTile(
              leading: const Icon(Icons.location_on_outlined),
              title: const Text('Dirección'),
              subtitle: Text('${salon.address}, ${salon.city}'),
            ),
            ListTile(
              leading: const Icon(Icons.phone_outlined),
              title: const Text('Teléfono'),
              subtitle: SelectableText(salon.phone),
            ),
            if (salon.email case final email?)
              ListTile(
                leading: const Icon(Icons.email_outlined),
                title: const Text('Email'),
                subtitle: SelectableText(email),
              ),
            const _SectionTitle('Horario'),
            if (salon.openingHoursByDay.isEmpty)
              ListTile(
                leading: const Icon(Icons.schedule_outlined),
                title: Text(salon.openingHours),
              )
            else
              ...salon.openingHoursByDay.entries.map(
                (entry) => ListTile(
                  leading: const Icon(Icons.schedule_outlined),
                  title: Text(entry.key),
                  trailing: Text(entry.value),
                ),
              ),
            const _SectionTitle('Servicios disponibles'),
            ...salon.services.map(
              (service) => Card(
                child: ListTile(
                  title: Text(service.name),
                  subtitle: Text('${service.durationMinutes} min'),
                  trailing: Text(
                    service.priceCents == null
                        ? 'Consultar'
                        : '${(service.priceCents! / 100).toStringAsFixed(2)} €',
                  ),
                  onTap: () => Navigator.pushNamed(
                    context,
                    AppRoute.booking,
                    arguments: BookingRouteArguments(salon, service),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 4),
        child: Text(text, style: Theme.of(context).textTheme.titleMedium),
      );
}

class BookingRouteArguments {
  const BookingRouteArguments(this.salon, this.service);

  final Salon salon;
  final SalonService service;
}
