class ExerciseCompletion {
  final String id;
  final String exerciseId;
  final String patientId;
  final DateTime completedAt;

  const ExerciseCompletion({
    required this.id,
    required this.exerciseId,
    required this.patientId,
    required this.completedAt,
  });
}
