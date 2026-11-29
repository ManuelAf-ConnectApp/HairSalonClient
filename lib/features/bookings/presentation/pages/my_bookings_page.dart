import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/error_message.dart';
import '../../../../core/widgets/error_state.dart';
import '../../domain/booking_failure.dart';
import '../../domain/booking_repository.dart';
import '../../domain/models.dart';

class MyBookingsPage extends StatefulWidget {
  const MyBookingsPage({super.key, this.onBrowseSalons});

  final VoidCallback? onBrowseSalons;

  @override
  State<MyBookingsPage> createState() => _MyBookingsPageState();
}

class _MyBookingsPageState extends State<MyBookingsPage> {
  late Future<List<Booking>> _bookings;

  @override
  void initState() {
    super.initState();
    _bookings = _load();
  }

  Future<List<Booking>> _load() =>
      context.read<BookingRepository>().getMyBookings();

  Future<void> _refresh() async {
    setState(() => _bookings = _load());
    await _bookings;
  }

  @override
  Widget build(BuildContext context) => DefaultTabController(
        length: 2,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Mis reservas'),
            bottom: const TabBar(
              tabs: [Tab(text: 'Próximas'), Tab(text: 'Historial')],
            ),
          ),
          body: FutureBuilder<List<Booking>>(
            future: _bookings,
            builder: (_, snapshot) {
              if (snapshot.hasError) {
                return ErrorState(
                  message: errorMessage(snapshot.error),
                  onRetry: _refresh,
                );
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final now = DateTime.now();
              final upcoming = snapshot.data!
                  .where((booking) =>
                      booking.status == BookingStatus.confirmed &&
                      booking.startAt.isAfter(now))
                  .toList();
              final history = snapshot.data!
                  .where((booking) => !upcoming.contains(booking))
                  .toList();
              return TabBarView(
                children: [
                  _BookingList(
                    bookings: upcoming,
                    emptyMessage: 'Aún no tienes reservas próximas.',
                    onBrowseSalons: widget.onBrowseSalons,
                    onChanged: _refresh,
                  ),
                  _BookingList(
                    bookings: history,
                    emptyMessage: 'Tu historial de reservas aparecerá aquí.',
                    onChanged: _refresh,
                  ),
                ],
              );
            },
          ),
        ),
      );
}

class _BookingList extends StatelessWidget {
  const _BookingList({
    required this.bookings,
    required this.emptyMessage,
    required this.onChanged,
    this.onBrowseSalons,
  });

  final List<Booking> bookings;
  final String emptyMessage;
  final Future<void> Function() onChanged;
  final VoidCallback? onBrowseSalons;

  @override
  Widget build(BuildContext context) {
    if (bookings.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(emptyMessage, textAlign: TextAlign.center),
              if (onBrowseSalons != null) ...[
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: onBrowseSalons,
                  child: const Text('Buscar peluquerías'),
                ),
              ],
            ],
          ),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: onChanged,
      child: ListView.separated(
        itemCount: bookings.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (_, index) => _BookingCard(
          booking: bookings[index],
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  const _BookingCard({required this.booking, required this.onChanged});

  final Booking booking;
  final Future<void> Function() onChanged;

  @override
  Widget build(BuildContext context) => ListTile(
        title: Text(booking.salonName),
        subtitle: Text(
          '${booking.serviceName}${booking.professionalName == null ? '' : ' · ${booking.professionalName}'}\n${_dateTime(booking.startAt)} · ${booking.id}',
        ),
        isThreeLine: true,
        trailing: _StatusBadge(status: booking.status),
        onTap: () async {
          final changed = await Navigator.push<bool>(
            context,
            MaterialPageRoute<bool>(
              builder: (_) => BookingDetailPage(booking: booking),
            ),
          );
          if (changed == true) onChanged();
        },
      );
}

class BookingDetailPage extends StatefulWidget {
  const BookingDetailPage({super.key, required this.booking});

  final Booking booking;

  @override
  State<BookingDetailPage> createState() => _BookingDetailPageState();
}

class _BookingDetailPageState extends State<BookingDetailPage> {
  var _cancelling = false;

  @override
  Widget build(BuildContext context) {
    final booking = widget.booking;
    return Scaffold(
      appBar: AppBar(title: const Text('Detalle de reserva')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(booking.salonName,
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(booking.salonAddress),
          const SizedBox(height: 16),
          _DetailRow('Servicio', booking.serviceName),
          if (booking.professionalName != null)
            _DetailRow('Profesional', booking.professionalName!),
          _DetailRow('Fecha y hora', _dateTime(booking.startAt)),
          _DetailRow('Duración',
              '${booking.endAt.difference(booking.startAt).inMinutes} min'),
          _DetailRow('Código', booking.id),
          _DetailRow('Estado', _statusText(booking.status)),
          const SizedBox(height: 16),
          if (booking.canCancel(DateTime.now()))
            OutlinedButton.icon(
              onPressed: _cancelling ? null : _confirmCancellation,
              icon: const Icon(Icons.cancel_outlined),
              label: Text(_cancelling ? 'Cancelando…' : 'Cancelar reserva'),
            )
          else if (booking.status == BookingStatus.confirmed)
            const Text(
                'Esta reserva ya no puede cancelarse por la política de 24 horas.'),
        ],
      ),
    );
  }

  Future<void> _confirmCancellation() async {
    final repository = context.read<BookingRepository>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Cancelar reserva?'),
        content:
            const Text('Esta acción no se puede deshacer en el modo demo.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Mantener'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Cancelar reserva'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _cancelling = true);
    try {
      await repository.cancelBooking(widget.booking.id);
      if (mounted) Navigator.pop(context, true);
    } on CancellationNotAllowed {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content:
                Text('Solo puedes cancelar con más de 24 horas de antelación.'),
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMessage(error))),
        );
      }
    } finally {
      if (mounted) setState(() => _cancelling = false);
    }
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) =>
      ListTile(title: Text(label), subtitle: Text(value));
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final BookingStatus status;

  @override
  Widget build(BuildContext context) => Text(
        _statusText(status),
        style: Theme.of(context).textTheme.labelMedium,
      );
}

String _dateTime(DateTime date) =>
    '${date.day}/${date.month}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';

String _statusText(BookingStatus status) => switch (status) {
      BookingStatus.pending => 'Pendiente',
      BookingStatus.confirmed => 'Confirmada',
      BookingStatus.cancelled => 'Cancelada',
      BookingStatus.completed => 'Completada',
    };
