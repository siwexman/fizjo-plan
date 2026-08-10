enum PushNotificationType { exerciseReminder, message, appointment, planUpdate }

class PushNotification {
  final String id;
  final String patientId;

  /// Physiotherapist the notification comes from, `null` for system messages.
  final String? physioId;
  final PushNotificationType type;
  final String title;
  final String body;
  final DateTime sentAt;
  final bool read;

  /// Route opened when the notification is tapped, `null` when it only informs.
  final String? route;

  const PushNotification({
    required this.id,
    required this.patientId,
    this.physioId,
    required this.type,
    required this.title,
    required this.body,
    required this.sentAt,
    required this.read,
    this.route,
  });

  PushNotification copyWith({bool? read}) => PushNotification(
    id: id,
    patientId: patientId,
    physioId: physioId,
    type: type,
    title: title,
    body: body,
    sentAt: sentAt,
    read: read ?? this.read,
    route: route,
  );
}
