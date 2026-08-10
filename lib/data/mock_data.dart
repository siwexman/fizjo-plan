import '../models/appointment.dart';
import '../models/exercise_completion.dart';
import '../models/message.dart';
import '../models/patient.dart';
import '../models/physiotherapist.dart';
import '../models/push_notification.dart';
import '../models/rehab_plan.dart';

class MockData {
  static const patientPassword = '12345';

  static const physio = Physiotherapist(
    id: 'phys-1',
    firstName: 'Anna',
    lastName: 'Kowalska',
    clinic: 'Gabinet FizjoMed',
    phone: '+48 600 100 200',
  );

  static const physio2 = Physiotherapist(
    id: 'phys-2',
    firstName: 'Piotr',
    lastName: 'Wisniewski',
    clinic: 'Centrum Rehabilitacji SportMed',
    phone: '+48 601 200 300',
  );

  static const physios = [physio, physio2];

  static Physiotherapist? physioById(String id) {
    for (final p in physios) {
      if (p.id == id) return p;
    }
    return null;
  }

  static const patient = Patient(
    id: 'pat-1',
    firstName: 'Jan',
    lastName: 'Nowak',
    email: 'test@test.com',
    phone: '+48 500 300 400',
    physioIds: ['phys-1', 'phys-2'],
    activePhysioId: 'phys-1',
  );

  static RehabilitationPlan get plan => RehabilitationPlan(
    id: 'plan-1',
    patientId: 'pat-1',
    physioId: 'phys-1',
    title: 'Rehabilitacja kolana',
    startDate: DateTime.now().subtract(const Duration(days: 4)),
    endDate: DateTime.now().add(const Duration(days: 23)),
    exercises: [
      const Exercise(
        id: 'ex-1',
        name: 'Zginanie kolana lezac',
        description:
            'Poloz sie na plecach. Powoli zginaj kolano, przyciagajac piete do posladka. Wracaj do pozycji wyjsciowej.',
        sets: 3,
        reps: 12,
        duration: Duration(minutes: 2),
        videoUrl:
            'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4',
      ),
      const Exercise(
        id: 'ex-2',
        name: 'Wznosy nog prostych',
        description:
            'Lezac na plecach, unies prosta noge do kata 45 stopni. Utrzymaj 3 sekundy i powoli opusc.',
        sets: 3,
        reps: 10,
        duration: Duration(minutes: 3),
        videoUrl:
            'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerJoyrides.mp4',
      ),
      const Exercise(
        id: 'ex-3',
        name: 'Slizg pietą',
        description:
            'Lezac, przesuwaj piete po podlozu w strone posladka zginajac kolano, a nastepnie prostuj.',
        sets: 3,
        reps: 15,
        duration: Duration(minutes: 2),
        videoUrl:
            'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerFun.mp4',
      ),
      const Exercise(
        id: 'ex-4',
        name: 'Mostek biodrowy',
        description:
            'Lezac na plecach z ugiegietymi kolanami, unies biodra do gory, napinajac posladki. Utrzymaj 3 s.',
        sets: 3,
        reps: 12,
        duration: Duration(minutes: 3),
        videoUrl:
            'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerMeltdowns.mp4',
      ),
      const Exercise(
        id: 'ex-5',
        name: 'Rozciaganie lydki',
        description:
            'Stan przy scianie. Oprzyj dlonie, jedna noge wyprostuj z tylu i dociskaj piete do podloza.',
        sets: 2,
        reps: 8,
        duration: Duration(minutes: 1, seconds: 30),
        videoUrl: null,
      ),
    ],
  );

  static List<RehabilitationPlan> get plans => [plan];

  static List<ExerciseCompletion> completions() {
    final today = DateTime.now();
    final yesterday = today.subtract(const Duration(days: 1));
    final twoDaysAgo = today.subtract(const Duration(days: 2));
    final threeDaysAgo = today.subtract(const Duration(days: 3));
    return [
      ExerciseCompletion(
        id: 'c1',
        exerciseId: 'ex-1',
        patientId: 'pat-1',
        completedAt: yesterday,
      ),
      ExerciseCompletion(
        id: 'c2',
        exerciseId: 'ex-2',
        patientId: 'pat-1',
        completedAt: yesterday,
      ),
      ExerciseCompletion(
        id: 'c3',
        exerciseId: 'ex-1',
        patientId: 'pat-1',
        completedAt: twoDaysAgo,
      ),
      ExerciseCompletion(
        id: 'c4',
        exerciseId: 'ex-2',
        patientId: 'pat-1',
        completedAt: twoDaysAgo,
      ),
      ExerciseCompletion(
        id: 'c5',
        exerciseId: 'ex-3',
        patientId: 'pat-1',
        completedAt: twoDaysAgo,
      ),
      ExerciseCompletion(
        id: 'c6',
        exerciseId: 'ex-1',
        patientId: 'pat-1',
        completedAt: threeDaysAgo,
      ),
      ExerciseCompletion(
        id: 'c7',
        exerciseId: 'ex-4',
        patientId: 'pat-1',
        completedAt: threeDaysAgo,
      ),
    ];
  }

  static List<Message> messages() {
    final now = DateTime.now();
    return [
      Message(
        id: 'm1',
        patientId: 'pat-1',
        physioId: 'phys-1',
        sender: MessageSender.physio,
        content: 'Dzien dobry! Witam w aplikacji. Jak sie czuje Pana kolano?',
        sentAt: now.subtract(const Duration(hours: 26)),
        read: true,
      ),
      Message(
        id: 'm2',
        patientId: 'pat-1',
        physioId: 'phys-1',
        sender: MessageSender.patient,
        content: 'Dzien dobry, troche boli po wczorajszym treningu.',
        sentAt: now.subtract(const Duration(hours: 25)),
        read: true,
      ),
      Message(
        id: 'm3',
        patientId: 'pat-1',
        physioId: 'phys-1',
        sender: MessageSender.physio,
        content:
            'To normalne. Prosze wykonywac cwiczenia z mniejsza intensywnoscia.',
        sentAt: now.subtract(const Duration(hours: 24)),
        read: true,
      ),
      Message(
        id: 'm4',
        patientId: 'pat-1',
        physioId: 'phys-1',
        sender: MessageSender.physio,
        content: 'Prosze o zdjecie kolana, jesli jest opuchlizna.',
        sentAt: now.subtract(const Duration(hours: 3)),
        read: false,
      ),
      Message(
        id: 'm5',
        patientId: 'pat-1',
        physioId: 'phys-2',
        sender: MessageSender.physio,
        content: 'Dzien dobry, przesylam plan na najblizszy tydzien.',
        sentAt: now.subtract(const Duration(days: 3)),
        read: true,
      ),
      Message(
        id: 'm6',
        patientId: 'pat-1',
        physioId: 'phys-2',
        sender: MessageSender.patient,
        content: 'Dziekuje, zaczynam od poniedzialku.',
        sentAt: now.subtract(const Duration(days: 2, hours: 23)),
        read: true,
      ),
    ];
  }

  static List<Appointment> appointments() {
    final now = DateTime.now();
    return [
      Appointment(
        id: 'a1',
        patientId: 'pat-1',
        physioId: 'phys-1',
        start: now.add(const Duration(days: 2, hours: 3)),
        end: now.add(const Duration(days: 2, hours: 3, minutes: 45)),
        status: AppointmentStatus.booked,
      ),
      Appointment(
        id: 'a2',
        patientId: 'pat-1',
        physioId: 'phys-1',
        start: now.subtract(const Duration(days: 5)),
        end: now
            .subtract(const Duration(days: 5))
            .add(const Duration(minutes: 45)),
        status: AppointmentStatus.completed,
      ),
    ];
  }

  static List<PushNotification> pushNotifications() {
    final now = DateTime.now();
    return [
      PushNotification(
        id: 'n1',
        patientId: 'pat-1',
        physioId: 'phys-1',
        type: PushNotificationType.message,
        title: 'Anna Kowalska',
        body: 'Prosze o zdjecie kolana, jesli jest opuchlizna.',
        sentAt: now.subtract(const Duration(hours: 3)),
        read: false,
        route: '/app/chat/phys-1',
      ),
      PushNotification(
        id: 'n2',
        patientId: 'pat-1',
        type: PushNotificationType.exerciseReminder,
        title: 'Czas na cwiczenia',
        body: 'Masz dzis do wykonania 5 cwiczen z planu Rehabilitacja kolana.',
        sentAt: now.subtract(const Duration(hours: 8)),
        read: false,
        route: '/app/plan',
      ),
      PushNotification(
        id: 'n3',
        patientId: 'pat-1',
        physioId: 'phys-1',
        type: PushNotificationType.appointment,
        title: 'Przypomnienie o wizycie',
        body: 'Wizyta u Anna Kowalska pojutrze o 12:00, Gabinet FizjoMed.',
        sentAt: now.subtract(const Duration(hours: 20)),
        read: false,
        route: '/app/appointments',
      ),
      PushNotification(
        id: 'n4',
        patientId: 'pat-1',
        physioId: 'phys-2',
        type: PushNotificationType.planUpdate,
        title: 'Zaktualizowany plan cwiczen',
        body:
            'Piotr Wisniewski dodal nowe cwiczenie: Rozciaganie lydki. '
            'Sprawdz szczegoly w planie.',
        sentAt: now.subtract(const Duration(days: 1, hours: 5)),
        read: true,
        route: '/app/plan',
      ),
      PushNotification(
        id: 'n5',
        patientId: 'pat-1',
        type: PushNotificationType.exerciseReminder,
        title: 'Czas na cwiczenia',
        body:
            'Wczoraj udalo Ci sie ukonczyc 2 z 5 cwiczen. Dokoncz dzisiejszy '
            'zestaw.',
        sentAt: now.subtract(const Duration(days: 1, hours: 8)),
        read: true,
        route: '/app/plan',
      ),
      PushNotification(
        id: 'n6',
        patientId: 'pat-1',
        physioId: 'phys-2',
        type: PushNotificationType.message,
        title: 'Piotr Wisniewski',
        body: 'Dzien dobry, przesylam plan na najblizszy tydzien.',
        sentAt: now.subtract(const Duration(days: 3)),
        read: true,
        route: '/app/chat/phys-2',
      ),
      PushNotification(
        id: 'n7',
        patientId: 'pat-1',
        physioId: 'phys-1',
        type: PushNotificationType.appointment,
        title: 'Wizyta zakonczona',
        body: 'Jak sie czujesz po wizycie? Napisz do swojego fizjoterapeuty.',
        sentAt: now.subtract(const Duration(days: 5)),
        read: true,
        route: '/app/chat/phys-1',
      ),
    ];
  }

  static List<Appointment> availableSlots() {
    final now = DateTime.now();
    final slots = <Appointment>[];
    for (var d = 1; d <= 14; d++) {
      final day = now.add(Duration(days: d));
      if (day.weekday == DateTime.sunday) continue;
      for (final hour in [9, 12, 15]) {
        final start = DateTime(day.year, day.month, day.day, hour, 0);
        slots.add(
          Appointment(
            id: 'slot-$d-$hour',
            patientId: 'pat-1',
            physioId: 'phys-1',
            start: start,
            end: start.add(const Duration(minutes: 45)),
            status: AppointmentStatus.booked,
          ),
        );
      }
    }
    return slots;
  }
}
