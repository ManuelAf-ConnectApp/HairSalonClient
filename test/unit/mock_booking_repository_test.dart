import 'package:flutter_test/flutter_test.dart';
import 'package:hair_salon_client/features/bookings/data/mock_booking_repository.dart';
import 'package:hair_salon_client/features/bookings/domain/booking_failure.dart';
import 'package:hair_salon_client/features/bookings/domain/models.dart';
import 'package:hair_salon_client/features/salons/domain/models.dart';

void main() {
  const salon = Salon(
      id: 's1',
      name: 'Luna Studio',
      city: 'Madrid',
      address: 'Calle Test',
      description: '',
      phone: '',
      openingHours: '',
      services: []);
  const service = SalonService(
      id: 's1-cut', salonId: 's1', name: 'Corte', durationMinutes: 60);

  DateTime nextOpenDay() {
    final candidate = DateTime.now().add(const Duration(days: 2));
    return candidate.weekday == DateTime.sunday
        ? candidate.add(const Duration(days: 1))
        : candidate;
  }

  test('rejects a duplicate confirmed slot', () async {
    final repository = MockBookingRepository();
    final day = nextOpenDay();
    final slot = AvailabilitySlot(
      startAt: DateTime(day.year, day.month, day.day, 10),
      endAt: DateTime(day.year, day.month, day.day, 11),
    );
    await repository.createBooking(salon: salon, service: service, slot: slot);
    expect(
        () => repository.createBooking(
            salon: salon, service: service, slot: slot),
        throwsA(isA<BookingConflict>()));
  });

  test('cancels a booking only before its cancellation deadline', () async {
    final repository = MockBookingRepository();
    final day = nextOpenDay();
    final slot = AvailabilitySlot(
      startAt: DateTime(day.year, day.month, day.day, 10),
      endAt: DateTime(day.year, day.month, day.day, 11),
    );
    final booking = await repository.createBooking(
        salon: salon, service: service, slot: slot);

    await repository.cancelBooking(booking.id);

    expect((await repository.getMyBookings()).single.status,
        BookingStatus.cancelled);
  });

  test('returns the same booking for a repeated idempotency key', () async {
    final repository = MockBookingRepository();
    final day = nextOpenDay();
    final slot = AvailabilitySlot(
      startAt: DateTime(day.year, day.month, day.day, 10),
      endAt: DateTime(day.year, day.month, day.day, 11),
    );

    final first = await repository.createBooking(
      salon: salon,
      service: service,
      slot: slot,
      idempotencyKey: 'request-1',
    );
    final second = await repository.createBooking(
      salon: salon,
      service: service,
      slot: slot,
      idempotencyKey: 'request-1',
    );

    expect(second.id, first.id);
    expect(await repository.getMyBookings(), hasLength(1));
  });
  test('clearing a session removes bookings and idempotency keys', () async {
    final repository = MockBookingRepository();
    final day = nextOpenDay();
    final slot = AvailabilitySlot(
      startAt: DateTime(day.year, day.month, day.day, 10),
      endAt: DateTime(day.year, day.month, day.day, 11),
    );
    await repository.createBooking(
        salon: salon,
        service: service,
        slot: slot,
        idempotencyKey: 'request-1');
    repository.clearSession();
    expect(await repository.getMyBookings(), isEmpty);
    await repository.createBooking(
        salon: salon,
        service: service,
        slot: slot,
        idempotencyKey: 'request-1');
    expect(await repository.getMyBookings(), hasLength(1));
  });
}
