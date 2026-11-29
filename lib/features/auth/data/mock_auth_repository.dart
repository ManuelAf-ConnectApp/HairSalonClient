import '../domain/auth_repository.dart';
import '../domain/auth_failure.dart';
import '../domain/auth_validators.dart';
import '../domain/customer_profile.dart';

class MockAuthRepository implements AuthRepository {
  bool _signedIn = false;
  String? _currentEmail;
  final Map<String, String> _passwords = {'demo@hairsalon.app': 'Demo1234'};
  final Map<String, CustomerProfile> _profiles = {
    'demo@hairsalon.app': const CustomerProfile(
      firstName: 'Cliente',
      lastName: 'Demo',
      city: 'Madrid',
      email: 'demo@hairsalon.app',
    ),
  };

  @override
  Future<bool> hasSession() async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return _signedIn;
  }

  @override
  Future<void> signIn(String email, String password) async {
    await Future<void>.delayed(const Duration(milliseconds: 450));
    final normalizedEmail = AuthValidators.normalizeEmail(email);
    if (_passwords[normalizedEmail] != password) {
      throw const AuthFailure('Email o contraseña incorrectos.');
    }
    _currentEmail = normalizedEmail;
    _signedIn = true;
  }

  @override
  Future<void> signUp(
      {required String firstName,
      required String lastName,
      required String city,
      required String email,
      required String password}) async {
    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (AuthValidators.requiredName(firstName) != null ||
        AuthValidators.requiredName(lastName) != null ||
        AuthValidators.requiredName(city) != null ||
        AuthValidators.email(email) != null ||
        AuthValidators.password(password) != null) {
      throw const AuthFailure('Revisa los datos introducidos.');
    }
    final normalizedEmail = AuthValidators.normalizeEmail(email);
    if (_passwords.containsKey(normalizedEmail)) {
      throw const AuthFailure(
          'No se ha podido crear la cuenta. Prueba con otro email.');
    }
    _passwords[normalizedEmail] = password;
    _profiles[normalizedEmail] = CustomerProfile(
      firstName: firstName.trim(),
      lastName: lastName.trim(),
      city: city.trim(),
      email: normalizedEmail,
    );
    _currentEmail = normalizedEmail;
    _signedIn = true;
  }

  @override
  Future<void> signOut() async {
    _signedIn = false;
    _currentEmail = null;
  }

  @override
  Future<void> requestPasswordReset(String email) async =>
      Future<void>.delayed(const Duration(milliseconds: 350));

  @override
  Future<CustomerProfile> getProfile() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final email = _currentEmail;
    final profile = email == null ? null : _profiles[email];
    if (!_signedIn || profile == null) {
      throw const AuthFailure('No hay una sesión activa.');
    }
    return profile;
  }

  @override
  Future<void> updateProfile(CustomerProfile profile) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final email = _currentEmail;
    if (!_signedIn || email == null || !_profiles.containsKey(email)) {
      throw const AuthFailure('No hay una sesión activa.');
    }
    if (AuthValidators.requiredName(profile.firstName) != null ||
        AuthValidators.requiredName(profile.lastName) != null ||
        AuthValidators.requiredName(profile.city) != null) {
      throw const AuthFailure('Revisa los datos del perfil.');
    }
    _profiles[email] = profile;
  }

  @override
  Future<void> deleteAccount() async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    final email = _currentEmail;
    if (email != null) {
      _passwords.remove(email);
      _profiles.remove(email);
    }
    _currentEmail = null;
    _signedIn = false;
  }
}
