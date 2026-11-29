import '../../../core/error/app_exception.dart';
import '../../../core/utils/mock_scenario.dart';
import '../domain/booking_repository.dart';
import '../domain/booking_failure.dart';
import '../domain/models.dart';
import '../../salons/domain/models.dart';
import '../../salons/domain/salon_repository.dart';
import '../../salons/data/mock_salon_repository.dart';

class MockBookingRepository implements BookingRepository {
  MockBookingRepository({
    SalonRepository? salonRepository,
    this.scenario = MockScenario.normal,
  }) : _salonRepository = salonRepository ?? MockSalonRepository();

  MockScenario scenario;
  final SalonRepository _salonRepository;
  final List<Booking> _bookings = [];
  int _sessionGeneration = 0;
  final Map<String, Booking> _bookingsByIdempotencyKey = {};

  void clearSession() {
    _sessionGeneration++;
    _bookings.clear();
    _bookingsByIdempotencyKey.clear();
  }

  @override
  Future<Booking> createBooking(
      {required Salon salon,
      required SalonService service,
      required AvailabilitySlot slot,
      String? professionalId,
      String? idempotencyKey}) async {
    final generation = _sessionGeneration;
    final existing = idempotencyKey == null
        ? null
        : _bookingsByIdempotencyKey[idempotencyKey];
    if (existing != null) return existing;
    await _simulateRequest();
    if (service.salonId != salon.id) throw const InvalidBookingSlot();
    if (professionalId != null &&
        (!service.supportedProfessionalIds.contains(professionalId) ||
            !salon.professionals
                .any((professional) => professional.id == professionalId))) {
      throw const InvalidBookingSlot();
    }
    final validSlots = await _salonRepository.getAvailableSlots(
      salonId: salon.id,
      serviceId: service.id,
      day: slot.startAt,
      professionalId: professionalId,
    );
    if (generation != _sessionGeneration) {
      throw StateError('The demo session has ended.');
    }
    final isValidSlot = validSlots.any((candidate) =>
        candidate.startAt == slot.startAt && candidate.endAt == slot.endAt);
    if (!isValidSlot) throw const InvalidBookingSlot();
    final isTaken = _bookings.any((booking) =>
        booking.salonId == salon.id &&
        booking.startAt.isBefore(slot.endAt) &&
        booking.endAt.isAfter(slot.startAt) &&
        booking.status == BookingStatus.confirmed);
    if (isTaken) throw const BookingConflict();
    final booking = Booking(
        id: 'DEM-${DateTime.now().millisecondsSinceEpoch}',
        salonId: salon.id,
        salonName: salon.name,
        salonAddress: salon.address,
        serviceId: service.id,
        serviceName: service.name,
        professionalName: professionalId == null
            ? null
            : salon.professionals
                .firstWhere((professional) => professional.id == professionalId)
                .displayName,
        startAt: slot.startAt,
        endAt: slot.endAt,
        status: BookingStatus.confirmed,
        createdAt: DateTime.now(),
        cancellationDeadline: slot.startAt.subtract(const Duration(hours: 24)));
    _bookings.add(booking);
    if (idempotencyKey != null) {
      _bookingsByIdempotencyKey[idempotencyKey] = booking;
    }
    return booking;
  }

  @override
  Future<void> cancelBooking(String bookingId) async {
    await _simulateRequest();
    final index = _bookings.indexWhere((booking) => booking.id == bookingId);
    if (index < 0 || !_bookings[index].canCancel(DateTime.now())) {
      throw const CancellationNotAllowed();
    }
    _bookings[index] =
        _bookings[index].copyWith(status: BookingStatus.cancelled);
  }

  @override
  Future<List<Booking>> getMyBookings() async {
    await _simulateRequest();
    return List.unmodifiable(
        _bookings..sort((a, b) => a.startAt.compareTo(b.startAt)));
  }

  Future<void> _simulateRequest() async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    switch (scenario) {
      case MockScenario.normal:
        return;
      case MockScenario.offline:
        throw const NetworkException();
      case MockScenario.timeout:
        throw const RequestTimeoutException();
      case MockScenario.internalError:
        throw const ServerException();
    }
  }
}
