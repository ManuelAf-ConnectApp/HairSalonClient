import 'models.dart';

abstract class SalonRepository {
  Future<List<Salon>> searchSalons({
    String city,
    String query,
    bool onlyAvailable,
    bool sortByName,
  });
  Future<List<AvailabilitySlot>> getAvailableSlots({
    required String salonId,
    required String serviceId,
    required DateTime day,
    String? professionalId,
  });
}
