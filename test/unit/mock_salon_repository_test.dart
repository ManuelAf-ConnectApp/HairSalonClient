import 'package:flutter_test/flutter_test.dart';
import 'package:hair_salon_client/core/error/app_exception.dart';
import 'package:hair_salon_client/core/utils/mock_scenario.dart';
import 'package:hair_salon_client/features/salons/data/mock_salon_repository.dart';

void main() {
  test('filters salons by city and query', () async {
    final repository = MockSalonRepository();

    final salons = await repository.searchSalons(city: 'Madrid', query: 'Luna');

    expect(salons, hasLength(1));
    expect(salons.single.name, 'Luna Studio');
  });

  test('models a recoverable offline error', () async {
    final repository = MockSalonRepository(scenario: MockScenario.offline);

    expect(repository.searchSalons(), throwsA(isA<NetworkException>()));
  });

  test('filters available salons and can order results by name', () async {
    final repository = MockSalonRepository();

    final salons = await repository.searchSalons(
      city: 'Valencia',
      onlyAvailable: true,
      sortByName: true,
    );

    expect(salons.map((salon) => salon.name), ['Norte Estilistas']);
  });

  test('availability slots use the selected service duration', () async {
    final repository = MockSalonRepository();
    var day = DateTime.now().add(const Duration(days: 2));
    if (day.weekday == DateTime.sunday) day = day.add(const Duration(days: 1));

    final slots = await repository.getAvailableSlots(
      salonId: 's1',
      serviceId: 's1-color',
      day: day,
    );

    expect(slots, isNotEmpty);
    expect(slots.first.endAt.difference(slots.first.startAt).inMinutes, 120);
  });
}
