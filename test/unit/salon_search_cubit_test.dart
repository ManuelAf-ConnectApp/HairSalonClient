import 'package:flutter_test/flutter_test.dart';
import 'package:hair_salon_client/features/salons/data/mock_salon_repository.dart';
import 'package:hair_salon_client/features/salons/presentation/salon_search_cubit.dart';

void main() {
  test('search keeps only the latest query result', () async {
    final cubit = SalonSearchCubit(MockSalonRepository());

    cubit.updateQuery('Luna');
    await Future<void>.delayed(const Duration(milliseconds: 10));
    cubit.updateQuery('Alma');
    await Future<void>.delayed(const Duration(milliseconds: 700));

    expect(cubit.state.salons.single.name, 'Alma Peluquería');
    await cubit.close();
  });
}
