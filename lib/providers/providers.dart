import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../data/mock_data.dart';
import '../models/appointment.dart';
import '../models/exercise_completion.dart';
import '../models/message.dart';
import '../models/notification_settings.dart';
import '../models/patient.dart';
import '../models/physiotherapist.dart';
import '../models/push_notification.dart';
import '../models/rehab_plan.dart';

const _uuid = Uuid();

/// UUID of this app installation, resolved before `runApp` and injected as a
/// [ProviderScope] override in `main.dart`.
final deviceIdProvider = Provider<String>(
  (ref) => throw UnimplementedError('deviceIdProvider must be overridden'),
);

/// All physiotherapists linked to the logged-in patient.
final patientPhysiosProvider = Provider<List<Physiotherapist>>((ref) {
  final patient = ref.watch(sessionProvider);
  if (patient == null) return const [];
  return patient.physioIds
      .map(MockData.physioById)
      .whereType<Physiotherapist>()
      .toList();
});

/// Lookup of a single physiotherapist by id, `null` when unknown.
final physioByIdProvider = Provider.family<Physiotherapist?, String>(
  (ref, id) => MockData.physioById(id),
);

/// The physiotherapist whose plan/chat/appointments are currently shown.
final activePhysioProvider = Provider<Physiotherapist>((ref) {
  final patient = ref.watch(sessionProvider);
  final active = patient == null
      ? null
      : MockData.physioById(patient.activePhysioId);
  return active ?? MockData.physio;
});

final plansProvider = Provider<List<RehabilitationPlan>>(
  (ref) => MockData.plans,
);

/// The rehabilitation plan belonging to the active physio, if any.
final activePlanProvider = Provider<RehabilitationPlan?>((ref) {
  final physio = ref.watch(activePhysioProvider);
  final plans = ref.watch(plansProvider);
  for (final p in plans) {
    if (p.physioId == physio.id) return p;
  }
  return null;
});

class SessionNotifier extends StateNotifier<Patient?> {
  SessionNotifier() : super(null);

  void login(Patient patient) => state = patient;
  void logout() => state = null;

  /// Links the patient as a client of another physiotherapist.
  /// Returns false if the physio id is unknown or already linked.
  bool addPhysio(String physioId) {
    final patient = state;
    if (patient == null) return false;
    if (MockData.physioById(physioId) == null) return false;
    if (patient.physioIds.contains(physioId)) return false;
    state = patient.copyWith(physioIds: [...patient.physioIds, physioId]);
    return true;
  }

  void removePhysio(String physioId) {
    final patient = state;
    if (patient == null || patient.physioIds.length <= 1) return;
    final remaining = patient.physioIds.where((id) => id != physioId).toList();
    final activeId = patient.activePhysioId == physioId
        ? remaining.first
        : patient.activePhysioId;
    state = patient.copyWith(physioIds: remaining, activePhysioId: activeId);
  }

  void setActivePhysio(String physioId) {
    final patient = state;
    if (patient == null || !patient.physioIds.contains(physioId)) return;
    state = patient.copyWith(activePhysioId: physioId);
  }
}

final sessionProvider = StateNotifierProvider<SessionNotifier, Patient?>(
  (ref) => SessionNotifier(),
);

class CompletionsNotifier extends StateNotifier<List<ExerciseCompletion>> {
  CompletionsNotifier() : super(MockData.completions());

  bool isDoneToday(String exerciseId) {
    final now = DateTime.now();
    return state.any(
      (c) => c.exerciseId == exerciseId && _isSameDay(c.completedAt, now),
    );
  }

  void markDone(String exerciseId, String patientId) {
    if (isDoneToday(exerciseId)) return;
    state = [
      ...state,
      ExerciseCompletion(
        id: _uuid.v4(),
        exerciseId: exerciseId,
        patientId: patientId,
        completedAt: DateTime.now(),
      ),
    ];
  }

  void unmarkDone(String exerciseId) {
    final now = DateTime.now();
    state = state
        .where(
          (c) =>
              !(c.exerciseId == exerciseId && _isSameDay(c.completedAt, now)),
        )
        .toList();
  }

  Set<DateTime> completedDays() {
    return state
        .map(
          (c) => DateTime(
            c.completedAt.year,
            c.completedAt.month,
            c.completedAt.day,
          ),
        )
        .toSet();
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

final completionsProvider =
    StateNotifierProvider<CompletionsNotifier, List<ExerciseCompletion>>(
      (ref) => CompletionsNotifier(),
    );

class MessagesNotifier extends StateNotifier<List<Message>> {
  MessagesNotifier() : super(MockData.messages());

  void markAllRead(String physioId) {
    state = [
      for (final m in state)
        if (!m.read && m.physioId == physioId) m.copyWith(read: true) else m,
    ];
  }

  void sendPatientMessage(
    String content, {
    required String physioId,
    String? imageUrl,
  }) {
    state = [
      ...state,
      Message(
        id: _uuid.v4(),
        patientId: MockData.patient.id,
        physioId: physioId,
        sender: MessageSender.patient,
        content: content,
        sentAt: DateTime.now(),
        read: true,
        imageUrl: imageUrl,
      ),
    ];
  }
}

final messagesProvider = StateNotifierProvider<MessagesNotifier, List<Message>>(
  (ref) => MessagesNotifier(),
);

/// Messages exchanged with a single physiotherapist, oldest first.
final physioMessagesProvider = Provider.family<List<Message>, String>((
  ref,
  physioId,
) {
  final messages = ref.watch(messagesProvider);
  return messages.where((m) => m.physioId == physioId).toList()
    ..sort((a, b) => a.sentAt.compareTo(b.sentAt));
});

/// One row of the chat list: a linked physiotherapist together with the state
/// of the conversation with them.
class ChatSummary {
  final Physiotherapist physio;
  final Message? lastMessage;
  final int unreadCount;

  const ChatSummary({
    required this.physio,
    required this.lastMessage,
    required this.unreadCount,
  });
}

/// Conversations shown on the chat list: one per linked physiotherapist,
/// most recently active first, those without any message last.
final chatSummariesProvider = Provider<List<ChatSummary>>((ref) {
  final physios = ref.watch(patientPhysiosProvider);
  final messages = ref.watch(messagesProvider);

  final summaries = <ChatSummary>[];
  for (final physio in physios) {
    final conversation = messages.where((m) => m.physioId == physio.id);
    Message? last;
    var unread = 0;
    for (final m in conversation) {
      if (last == null || m.sentAt.isAfter(last.sentAt)) last = m;
      if (!m.read) unread++;
    }
    summaries.add(
      ChatSummary(physio: physio, lastMessage: last, unreadCount: unread),
    );
  }

  summaries.sort((a, b) {
    final aAt = a.lastMessage?.sentAt;
    final bAt = b.lastMessage?.sentAt;
    if (aAt == null && bAt == null) {
      return a.physio.fullName.compareTo(b.physio.fullName);
    }
    if (aAt == null) return 1;
    if (bAt == null) return -1;
    return bAt.compareTo(aAt);
  });

  return summaries;
});

class AvailableSlotsNotifier extends StateNotifier<List<Appointment>> {
  AvailableSlotsNotifier() : super(MockData.availableSlots());

  void remove(String id) {
    state = state.where((s) => s.id != id).toList();
  }
}

final availableSlotsProvider =
    StateNotifierProvider<AvailableSlotsNotifier, List<Appointment>>(
      (ref) => AvailableSlotsNotifier(),
    );

/// Available slots offered by the physiotherapist currently active for the
/// patient.
final activePhysioAvailableSlotsProvider = Provider<List<Appointment>>((ref) {
  final slots = ref.watch(availableSlotsProvider);
  final physio = ref.watch(activePhysioProvider);
  return slots.where((s) => s.physioId == physio.id).toList();
});

class AppointmentsNotifier extends StateNotifier<List<Appointment>> {
  AppointmentsNotifier(this._ref) : super(MockData.appointments());

  final Ref _ref;

  void cancel(String id) {
    state = [
      for (final a in state)
        if (a.id == id) a.copyWith(status: AppointmentStatus.cancelled) else a,
    ];
  }

  void book(Appointment slot) {
    state = [...state, slot];
    _ref.read(availableSlotsProvider.notifier).remove(slot.id);
  }
}

final appointmentsProvider =
    StateNotifierProvider<AppointmentsNotifier, List<Appointment>>(
      (ref) => AppointmentsNotifier(ref),
    );

/// Appointments with the physiotherapist currently active for the patient.
final activePhysioAppointmentsProvider = Provider<List<Appointment>>((ref) {
  final appointments = ref.watch(appointmentsProvider);
  final physio = ref.watch(activePhysioProvider);
  return appointments.where((a) => a.physioId == physio.id).toList();
});

class NotificationSettingsNotifier extends StateNotifier<NotificationSettings> {
  NotificationSettingsNotifier() : super(const NotificationSettings());

  void update(NotificationSettings Function(NotificationSettings) updater) {
    state = updater(state);
  }
}

final notificationSettingsProvider =
    StateNotifierProvider<NotificationSettingsNotifier, NotificationSettings>(
      (ref) => NotificationSettingsNotifier(),
    );

class PushNotificationsNotifier extends StateNotifier<List<PushNotification>> {
  PushNotificationsNotifier() : super(MockData.pushNotifications());

  void markRead(String id) {
    state = [
      for (final n in state)
        if (n.id == id) n.copyWith(read: true) else n,
    ];
  }

  void markAllRead() {
    state = [
      for (final n in state)
        if (n.read) n else n.copyWith(read: true),
    ];
  }

  void remove(String id) {
    state = state.where((n) => n.id != id).toList();
  }

  /// Simulates an incoming push, e.g. from a debug button.
  void receive({
    required PushNotificationType type,
    required String title,
    required String body,
    String? physioId,
    String? route,
  }) {
    state = [
      PushNotification(
        id: _uuid.v4(),
        patientId: MockData.patient.id,
        physioId: physioId,
        type: type,
        title: title,
        body: body,
        sentAt: DateTime.now(),
        read: false,
        route: route,
      ),
      ...state,
    ];
  }
}

final pushNotificationsProvider =
    StateNotifierProvider<PushNotificationsNotifier, List<PushNotification>>(
      (ref) => PushNotificationsNotifier(),
    );

/// Notifications the patient would actually see, filtered by their settings
/// and newest first.
final visiblePushNotificationsProvider = Provider<List<PushNotification>>((
  ref,
) {
  final settings = ref.watch(notificationSettingsProvider);
  if (!settings.enabled) return const [];

  final notifications = ref.watch(pushNotificationsProvider);
  return notifications.where((n) {
    switch (n.type) {
      case PushNotificationType.exerciseReminder:
        return settings.dailyReminder;
      case PushNotificationType.message:
        return settings.messageNotifications;
      case PushNotificationType.appointment:
        return settings.appointmentReminders;
      case PushNotificationType.planUpdate:
        return true;
    }
  }).toList()..sort((a, b) => b.sentAt.compareTo(a.sentAt));
});

/// Badge count for the unread, currently visible notifications.
final unreadPushNotificationCountProvider = Provider<int>((ref) {
  final visible = ref.watch(visiblePushNotificationsProvider);
  return visible.where((n) => !n.read).length;
});
