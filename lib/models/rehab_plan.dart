class Exercise {
  final String id;
  final String name;
  final String description;
  final int sets;
  final int reps;
  final Duration duration;
  final String? videoUrl;

  const Exercise({
    required this.id,
    required this.name,
    required this.description,
    required this.sets,
    required this.reps,
    required this.duration,
    this.videoUrl,
  });

  String get setsRepsLabel => '$sets x $reps';
}

class RehabilitationPlan {
  final String id;
  final String patientId;
  final String physioId;
  final String title;
  final DateTime startDate;
  final DateTime endDate;
  final List<Exercise> exercises;

  const RehabilitationPlan({
    required this.id,
    required this.patientId,
    required this.physioId,
    required this.title,
    required this.startDate,
    required this.endDate,
    required this.exercises,
  });

  int get totalDays => endDate.difference(startDate).inDays + 1;
}
