class Patient {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String? phone;
  final List<String> physioIds;
  final String activePhysioId;

  const Patient({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.phone,
    required this.physioIds,
    required this.activePhysioId,
  });

  String get fullName => '$firstName $lastName';

  Patient copyWith({List<String>? physioIds, String? activePhysioId}) =>
      Patient(
        id: id,
        firstName: firstName,
        lastName: lastName,
        email: email,
        phone: phone,
        physioIds: physioIds ?? this.physioIds,
        activePhysioId: activePhysioId ?? this.activePhysioId,
      );
}
