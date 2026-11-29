import 'package:flutter_test/flutter_test.dart';
import 'package:hair_salon_client/features/auth/data/mock_auth_repository.dart';
import 'package:hair_salon_client/features/auth/domain/auth_failure.dart';
import 'package:hair_salon_client/features/auth/domain/customer_profile.dart';

void main() {
  test('demo credentials start a mock session', () async {
    final repository = MockAuthRepository();

    await repository.signIn('demo@hairsalon.app', 'Demo1234');

    expect(await repository.hasSession(), isTrue);
  });

  test('incorrect credentials have a neutral error', () async {
    final repository = MockAuthRepository();

    expect(repository.signIn('unknown@example.com', 'wrong'),
        throwsA(isA<AuthFailure>()));
  });

  test('registration normalizes email and prevents duplicate accounts',
      () async {
    final repository = MockAuthRepository();

    await repository.signUp(
      firstName: 'Ana',
      lastName: 'García',
      city: 'Madrid',
      email: ' ANA@example.com ',
      password: 'Password1',
    );

    expect(
      repository.signUp(
        firstName: 'Ana',
        lastName: 'García',
        city: 'Madrid',
        email: 'ana@EXAMPLE.com',
        password: 'Password1',
      ),
      throwsA(isA<AuthFailure>()),
    );
  });

  test('a registered customer can sign in again after signing out', () async {
    final repository = MockAuthRepository();

    await repository.signUp(
      firstName: 'Ana',
      lastName: 'García',
      city: 'Madrid',
      email: 'ana@example.com',
      password: 'Password1',
    );
    await repository.signOut();
    await repository.signIn(' ANA@example.com ', 'Password1');

    expect((await repository.getProfile()).firstName, 'Ana');
  });

  test('profile data can be updated during an active session', () async {
    final repository = MockAuthRepository();

    await repository.signIn('demo@hairsalon.app', 'Demo1234');
    final profile = await repository.getProfile();
    await repository.updateProfile(
      CustomerProfile(
        firstName: 'Ana',
        lastName: 'García',
        city: 'Valencia',
        email: profile.email,
      ),
    );

    expect((await repository.getProfile()).city, 'Valencia');
  });
}
