class NotificationSettings {
  final bool enabled;
  final bool dailyReminder;
  final bool messageNotifications;
  final bool appointmentReminders;
  final int reminderHour;
  final int reminderMinute;

  const NotificationSettings({
    this.enabled = true,
    this.dailyReminder = true,
    this.messageNotifications = true,
    this.appointmentReminders = true,
    this.reminderHour = 9,
    this.reminderMinute = 0,
  });

  String get reminderTimeLabel =>
      '${reminderHour.toString().padLeft(2, '0')}:${reminderMinute.toString().padLeft(2, '0')}';

  NotificationSettings copyWith({
    bool? enabled,
    bool? dailyReminder,
    bool? messageNotifications,
    bool? appointmentReminders,
    int? reminderHour,
    int? reminderMinute,
  }) {
    return NotificationSettings(
      enabled: enabled ?? this.enabled,
      dailyReminder: dailyReminder ?? this.dailyReminder,
      messageNotifications: messageNotifications ?? this.messageNotifications,
      appointmentReminders: appointmentReminders ?? this.appointmentReminders,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
    );
  }
}
