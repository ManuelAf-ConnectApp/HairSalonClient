class CustomerProfile {
  const CustomerProfile({
    required this.firstName,
    required this.lastName,
    required this.city,
    required this.email,
    this.address,
    this.phone,
  });

  final String firstName;
  final String lastName;
  final String city;
  final String email;
  final String? address;
  final String? phone;

  CustomerProfile copyWith({
    String? firstName,
    String? lastName,
    String? city,
    String? address,
    String? phone,
  }) =>
      CustomerProfile(
        firstName: firstName ?? this.firstName,
        lastName: lastName ?? this.lastName,
        city: city ?? this.city,
        email: email,
        address: address ?? this.address,
        phone: phone ?? this.phone,
      );
}
