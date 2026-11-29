import 'customer_profile.dart';

abstract class AuthRepository {
  Future<bool> hasSession();
  Future<void> signIn(String email, String password);
  Future<void> signUp(
      {required String firstName,
      required String lastName,
      required String city,
      required String email,
      required String password});
  Future<void> signOut();
  Future<void> requestPasswordReset(String email);
  Future<CustomerProfile> getProfile();
  Future<void> updateProfile(CustomerProfile profile);
  Future<void> deleteAccount();
}
