class Salon {
  const Salon({
    required this.id,
    required this.name,
    required this.city,
    required this.address,
    required this.description,
    required this.phone,
    required this.openingHours,
    required this.services,
    this.professionals = const [],
    this.email,
    this.imageUrl,
    this.openingHoursByDay = const {},
    this.hasAvailability = true,
  });

  final String id;
  final String name;
  final String city;
  final String address;
  final String description;
  final String phone;
  final String openingHours;
  final List<SalonService> services;
  final List<Professional> professionals;
  final String? email;
  final String? imageUrl;
  final Map<String, String> openingHoursByDay;
  final bool hasAvailability;
}

class SalonService {
  const SalonService({
    required this.id,
    required this.salonId,
    required this.name,
    required this.durationMinutes,
    this.priceCents,
    this.supportedProfessionalIds = const [],
  });

  final String id;
  final String salonId;
  final String name;
  final int durationMinutes;
  final int? priceCents;
  final List<String> supportedProfessionalIds;
}

class Professional {
  const Professional({required this.id, required this.displayName});

  final String id;
  final String displayName;
}

class AvailabilitySlot {
  const AvailabilitySlot({
    required this.startAt,
    required this.endAt,
    this.professionalId,
  });
  final DateTime startAt;
  final DateTime endAt;
  final String? professionalId;
}
