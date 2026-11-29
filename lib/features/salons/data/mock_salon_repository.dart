import '../../../core/error/app_exception.dart';
import '../../../core/utils/mock_scenario.dart';
import '../domain/models.dart';
import '../domain/salon_repository.dart';

class MockSalonRepository implements SalonRepository {
  MockSalonRepository({this.scenario = MockScenario.normal});

  static const _delay = Duration(milliseconds: 350);
  MockScenario scenario;
  final List<Salon> _salons = [
    const Salon(
        id: 's1',
        name: 'Luna Studio',
        city: 'Madrid',
        address: 'Calle de Fuencarral, 82',
        description: 'Corte y color en un espacio luminoso.',
        phone: '+34 910 000 101',
        openingHours: 'L–V 10:00–19:00 · S 10:00–14:00',
        email: 'hola@lunastudio.demo',
        openingHoursByDay: {
          'Lunes–Viernes': '10:00–19:00',
          'Sábado': '10:00–14:00',
          'Domingo': 'Cerrado',
        },
        professionals: [
          Professional(id: 's1-ana', displayName: 'Ana'),
          Professional(id: 's1-laura', displayName: 'Laura'),
        ],
        services: [
          SalonService(
              id: 's1-cut',
              salonId: 's1',
              name: 'Corte y peinado',
              durationMinutes: 60,
              priceCents: 3500),
          SalonService(
              id: 's1-color',
              salonId: 's1',
              name: 'Color',
              durationMinutes: 120,
              priceCents: 6500,
              supportedProfessionalIds: ['s1-ana', 's1-laura'])
        ]),
    const Salon(
        id: 's2',
        name: 'Brisa Hair Lab',
        city: 'Madrid',
        address: 'Calle de Toledo, 41',
        description: 'Servicios de imagen y cuidado capilar.',
        phone: '+34 910 000 102',
        openingHours: 'M–S 09:30–18:30',
        openingHoursByDay: {
          'Lunes': 'Cerrado',
          'Martes–Sábado': '09:30–18:30',
          'Domingo': 'Cerrado',
        },
        services: [
          SalonService(
              id: 's2-cut',
              salonId: 's2',
              name: 'Corte',
              durationMinutes: 45,
              priceCents: 2800),
          SalonService(
              id: 's2-treatment',
              salonId: 's2',
              name: 'Tratamiento',
              durationMinutes: 45,
              priceCents: 3000)
        ]),
    const Salon(
        id: 's3',
        name: 'Rizo & Seda',
        city: 'Valencia',
        address: 'Carrer de Colón, 25',
        description: 'Especialistas en textura y cuidado.',
        phone: '+34 960 000 201',
        openingHours: 'L–V 10:00–20:00 · S 10:00–15:00',
        hasAvailability: false,
        openingHoursByDay: {
          'Lunes–Viernes': '10:00–20:00',
          'Sábado': '10:00–15:00',
          'Domingo': 'Cerrado',
        },
        services: [
          SalonService(
              id: 's3-cut',
              salonId: 's3',
              name: 'Corte especializado',
              durationMinutes: 75,
              priceCents: 4200)
        ]),
    const Salon(
        id: 's4',
        name: 'Norte Estilistas',
        city: 'Valencia',
        address: 'Avinguda del Regne, 68',
        description: 'Estilismo contemporáneo.',
        phone: '+34 960 000 202',
        openingHours: 'M–S 10:00–19:00',
        openingHoursByDay: {
          'Lunes': 'Cerrado',
          'Martes–Sábado': '10:00–19:00',
          'Domingo': 'Cerrado',
        },
        services: [
          SalonService(
              id: 's4-cut',
              salonId: 's4',
              name: 'Corte y lavado',
              durationMinutes: 60,
              priceCents: 3300)
        ]),
    const Salon(
        id: 's5',
        name: 'Alma Peluquería',
        city: 'Madrid',
        address: 'Calle de Ibiza, 13',
        description: 'Atención personal para tu cabello.',
        phone: '+34 910 000 103',
        openingHours: 'L–S 10:00–19:00',
        openingHoursByDay: {
          'Lunes–Sábado': '10:00–19:00',
          'Domingo': 'Cerrado',
        },
        services: [
          SalonService(
              id: 's5-cut',
              salonId: 's5',
              name: 'Corte',
              durationMinutes: 50,
              priceCents: 3000)
        ]),
  ];

  @override
  Future<List<Salon>> searchSalons({
    String city = '',
    String query = '',
    bool onlyAvailable = false,
    bool sortByName = false,
  }) async {
    await _simulateRequest();
    final normalizedCity = city.trim().toLowerCase();
    final normalizedQuery = query.trim().toLowerCase();
    final results = _salons
        .where((salon) =>
            (normalizedCity.isEmpty ||
                salon.city.toLowerCase().contains(normalizedCity)) &&
            (normalizedQuery.isEmpty ||
                salon.name.toLowerCase().contains(normalizedQuery)) &&
            (!onlyAvailable || salon.hasAvailability))
        .toList();
    if (sortByName) {
      results.sort((first, second) => first.name.compareTo(second.name));
    }
    return results;
  }

  @override
  Future<List<AvailabilitySlot>> getAvailableSlots(
      {required String salonId,
      required String serviceId,
      required DateTime day,
      String? professionalId}) async {
    await _simulateRequest();
    if (_salons.every((salon) => salon.id != salonId) ||
        _salons
            .firstWhere((salon) => salon.id == salonId)
            .services
            .every((service) => service.id != serviceId)) {
      throw const ServerException();
    }
    if (!_salons.firstWhere((salon) => salon.id == salonId).hasAvailability) {
      return const [];
    }
    final base = DateTime(day.year, day.month, day.day);
    final salon = _salons.firstWhere((salon) => salon.id == salonId);
    final service =
        salon.services.firstWhere((service) => service.id == serviceId);
    if (professionalId != null &&
        !service.supportedProfessionalIds.contains(professionalId)) {
      return const [];
    }
    if (_isClosedDay(salon.id, base) ||
        base.isBefore(DateTime(
            DateTime.now().year, DateTime.now().month, DateTime.now().day))) {
      return const [];
    }
    final closingMinutes = _closingMinutes(salon.id);
    return [10, 11, 12, 16, 17]
        .map((hour) => AvailabilitySlot(
            startAt: base.add(Duration(hours: hour)),
            endAt: base
                .add(Duration(hours: hour, minutes: service.durationMinutes)),
            professionalId: professionalId))
        .where((slot) =>
            slot.endAt.hour * 60 + slot.endAt.minute <= closingMinutes)
        .toList();
  }

  bool _isClosedDay(String salonId, DateTime day) {
    if (day.weekday == DateTime.sunday) return true;
    return day.weekday == DateTime.monday &&
        (salonId == 's2' || salonId == 's4');
  }

  int _closingMinutes(String salonId) => switch (salonId) {
        's2' => 18 * 60 + 30,
        's3' => 20 * 60,
        _ => 19 * 60,
      };

  Future<void> _simulateRequest() async {
    await Future<void>.delayed(_delay);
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
