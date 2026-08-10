enum AppointmentStatus { booked, completed, cancelled }

class Appointment {
  final String id;
  final String patientId;
  final String physioId;
  final DateTime start;
  final DateTime end;
  final AppointmentStatus status;

  const Appointment({
    required this.id,
    required this.patientId,
    required this.physioId,
    required this.start,
    required this.end,
    required this.status,
  });

  bool get isUpcoming =>
      status == AppointmentStatus.booked && start.isAfter(DateTime.now());
  bool get isPast => !isUpcoming;

  Appointment copyWith({AppointmentStatus? status}) => Appointment(
    id: id,
    patientId: patientId,
    physioId: physioId,
    start: start,
    end: end,
    status: status ?? this.status,
  );
}
