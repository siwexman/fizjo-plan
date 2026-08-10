enum MessageSender { patient, physio }

class Message {
  final String id;
  final String patientId;
  final String physioId;
  final MessageSender sender;
  final String content;
  final DateTime sentAt;
  final bool read;
  final String? imageUrl;

  const Message({
    required this.id,
    required this.patientId,
    required this.physioId,
    required this.sender,
    required this.content,
    required this.sentAt,
    required this.read,
    this.imageUrl,
  });

  Message copyWith({bool? read}) => Message(
    id: id,
    patientId: patientId,
    physioId: physioId,
    sender: sender,
    content: content,
    sentAt: sentAt,
    read: read ?? this.read,
    imageUrl: imageUrl,
  );
}
