import 'models.dart';
import '../../salons/domain/models.dart';

abstract class BookingRepository {
  Future<Booking> createBooking({
    required Salon salon,
    required SalonService service,
    required AvailabilitySlot slot,
    String? professionalId,
    String? idempotencyKey,
  });
  Future<List<Booking>> getMyBookings();
  Future<void> cancelBooking(String bookingId);
}
