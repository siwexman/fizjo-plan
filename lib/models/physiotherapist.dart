class Physiotherapist {
  final String id;
  final String firstName;
  final String lastName;
  final String? clinic;
  final String? phone;

  const Physiotherapist({
    required this.id,
    required this.firstName,
    required this.lastName,
    this.clinic,
    this.phone,
  });

  String get fullName => '$firstName $lastName';
}
