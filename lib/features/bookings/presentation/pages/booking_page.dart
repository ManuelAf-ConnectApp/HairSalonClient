import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/router/app_shell_cubit.dart';
import '../../../../core/error/error_message.dart';
import '../../../../core/widgets/error_state.dart';
import '../availability_cubit.dart';
import '../../../salons/domain/models.dart';
import '../../../salons/domain/salon_repository.dart';
import '../../domain/booking_failure.dart';
import '../../domain/booking_repository.dart';
import '../../domain/models.dart';

class BookingPage extends StatefulWidget {
  const BookingPage({super.key, required this.salon, required this.service});

  final Salon salon;
  final SalonService service;

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  late DateTime _day;
  late final AvailabilityCubit _availability;
  AvailabilitySlot? _selectedSlot;
  Professional? _professional;
  String? _idempotencyKey;
  var _reviewing = false;
  var _submitting = false;

  @override
  void initState() {
    super.initState();
    _day = DateTime.now().add(const Duration(days: 1));
    _availability = AvailabilityCubit(context.read<SalonRepository>());
    _loadSlots();
  }

  @override
  void dispose() {
    _availability.close();
    super.dispose();
  }

  void _loadSlots() => _availability.load(
        salonId: widget.salon.id,
        serviceId: widget.service.id,
        day: _day,
        professionalId: _professional?.id,
      );

  String _time(DateTime date) =>
      '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';

  String _date(DateTime date) => '${date.day}/${date.month}/${date.year}';

  @override
  Widget build(BuildContext context) => BlocProvider.value(
        value: _availability,
        child: Scaffold(
          appBar: AppBar(
            title: Text(_reviewing ? 'Revisar reserva' : 'Reservar cita'),
            leading: _reviewing
                ? IconButton(
                    tooltip: 'Volver a los horarios',
                    icon: const Icon(Icons.arrow_back),
                    onPressed: _submitting
                        ? null
                        : () => setState(() => _reviewing = false),
                  )
                : null,
          ),
          body: _reviewing ? _review() : _selection(),
        ),
      );

  Widget _selection() => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(widget.salon.name,
              style: Theme.of(context).textTheme.titleLarge),
          Text(widget.service.name),
          const SizedBox(height: 16),
          if (_supportedProfessionals.isNotEmpty) ...[
            DropdownButtonFormField<Professional?>(
              initialValue: _professional,
              decoration: const InputDecoration(labelText: 'Profesional'),
              items: [
                const DropdownMenuItem<Professional?>(
                  value: null,
                  child: Text('Cualquiera'),
                ),
                ..._supportedProfessionals.map(
                  (professional) => DropdownMenuItem<Professional?>(
                    value: professional,
                    child: Text(professional.displayName),
                  ),
                ),
              ],
              onChanged: (professional) => setState(() {
                _professional = professional;
                _selectedSlot = null;
                _idempotencyKey = null;
                _loadSlots();
              }),
            ),
            const SizedBox(height: 16),
          ],
          OutlinedButton.icon(
            icon: const Icon(Icons.calendar_today),
            label: Text(_date(_day)),
            onPressed: _chooseDay,
          ),
          const SizedBox(height: 16),
          BlocBuilder<AvailabilityCubit, AvailabilityState>(
            builder: (_, state) => switch (state.status) {
              AvailabilityStatus.initial ||
              AvailabilityStatus.loading =>
                const Center(child: CircularProgressIndicator()),
              AvailabilityStatus.failure => ErrorState(
                  message: errorMessage(state.error),
                  onRetry: _loadSlots,
                ),
              AvailabilityStatus.empty => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    'No hay horarios disponibles para esta fecha. Prueba otro día.',
                  ),
                ),
              AvailabilityStatus.success => Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: state.slots
                      .map(
                        (slot) => ChoiceChip(
                          label: Text(_time(slot.startAt)),
                          selected: _selectedSlot == slot,
                          onSelected: (_) =>
                              setState(() => _selectedSlot = slot),
                        ),
                      )
                      .toList(),
                ),
            },
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _selectedSlot == null
                ? null
                : () => setState(() => _reviewing = true),
            child: const Text('Revisar reserva'),
          ),
        ],
      );

  Widget _review() {
    final slot = _selectedSlot!;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Resumen', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        _SummaryRow(label: 'Peluquería', value: widget.salon.name),
        _SummaryRow(label: 'Dirección', value: widget.salon.address),
        _SummaryRow(label: 'Servicio', value: widget.service.name),
        if (_professional != null)
          _SummaryRow(label: 'Profesional', value: _professional!.displayName),
        _SummaryRow(label: 'Fecha', value: _date(slot.startAt)),
        _SummaryRow(label: 'Hora', value: _time(slot.startAt)),
        _SummaryRow(
            label: 'Duración', value: '${widget.service.durationMinutes} min'),
        if (widget.service.priceCents != null)
          _SummaryRow(
            label: 'Precio',
            value: '${(widget.service.priceCents! / 100).toStringAsFixed(2)} €',
          ),
        const SizedBox(height: 12),
        const Text('Cancelación gratuita hasta 24 horas antes de la cita.'),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: _submitting ? null : _confirm,
          child: _submitting
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Confirmar reserva'),
        ),
      ],
    );
  }

  Future<void> _chooseDay() async {
    final value = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 60)),
    );
    if (value != null) {
      setState(() {
        _day = value;
        _selectedSlot = null;
        _idempotencyKey = null;
        _loadSlots();
      });
    }
  }

  Future<void> _confirm() async {
    setState(() => _submitting = true);
    try {
      _idempotencyKey ??=
          '${widget.salon.id}-${widget.service.id}-${_selectedSlot!.startAt.microsecondsSinceEpoch}';
      final booking = await context.read<BookingRepository>().createBooking(
            salon: widget.salon,
            service: widget.service,
            slot: _selectedSlot!,
            professionalId: _professional?.id,
            idempotencyKey: _idempotencyKey,
          );
      if (!mounted) return;
      await _showSuccess(booking);
    } on BookingConflict {
      if (mounted) {
        setState(() {
          _reviewing = false;
          _selectedSlot = null;
          _idempotencyKey = null;
          _loadSlots();
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('La hora ya no está disponible. Elige otro horario.'),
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
      if (mounted) setState(() => _submitting = false);
    }
  }

  List<Professional> get _supportedProfessionals => widget.salon.professionals
      .where(
        (professional) =>
            widget.service.supportedProfessionalIds.contains(professional.id),
      )
      .toList();

  Future<void> _showSuccess(Booking booking) => showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Reserva confirmada'),
          content: Text(
            'Código: ${booking.id}\n${_date(booking.startAt)} · ${_time(booking.startAt)}',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                context.read<AppShellCubit>().select(1);
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
              child: const Text('Ver mis reservas'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
              child: const Text('Volver a inicio'),
            ),
          ],
        ),
      );
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 100, child: Text(label)),
            Expanded(child: Text(value)),
          ],
        ),
      );
}
