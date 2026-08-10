import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../providers/providers.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final patient = ref.watch(sessionProvider);
    final notif = ref.watch(notificationSettingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // User info
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                    child: Text(
                      _initials(patient?.fullName),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          patient?.fullName ?? 'Pacjent',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          patient?.email ?? '',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        if (patient?.phone != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            patient!.phone!,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Notification settings
          Text('Powiadomienia', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Powiadomienia wlaczone'),
                  value: notif.enabled,
                  activeThumbColor: AppColors.primary,
                  onChanged: (v) => ref
                      .read(notificationSettingsProvider.notifier)
                      .update((s) => s.copyWith(enabled: v)),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Codzienne przypomnienie o cwiczeniach'),
                  value: notif.dailyReminder && notif.enabled,
                  activeThumbColor: AppColors.primary,
                  onChanged: notif.enabled
                      ? (v) => ref
                            .read(notificationSettingsProvider.notifier)
                            .update((s) => s.copyWith(dailyReminder: v))
                      : null,
                ),
                if (notif.dailyReminder && notif.enabled)
                  ListTile(
                    leading: const Icon(
                      Icons.access_time,
                      color: AppColors.primary,
                    ),
                    title: const Text('Godzina przypomnienia'),
                    trailing: TextButton(
                      onPressed: () => _pickTime(context, ref),
                      child: Text(
                        notif.reminderTimeLabel,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Powiadomienia o wiadomosciach'),
                  value: notif.messageNotifications && notif.enabled,
                  activeThumbColor: AppColors.primary,
                  onChanged: notif.enabled
                      ? (v) => ref
                            .read(notificationSettingsProvider.notifier)
                            .update((s) => s.copyWith(messageNotifications: v))
                      : null,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Przypomnienia o wizytach'),
                  value: notif.appointmentReminders && notif.enabled,
                  activeThumbColor: AppColors.primary,
                  onChanged: notif.enabled
                      ? (v) => ref
                            .read(notificationSettingsProvider.notifier)
                            .update((s) => s.copyWith(appointmentReminders: v))
                      : null,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Logout
          ElevatedButton(
            onPressed: () {
              ref.read(sessionProvider.notifier).logout();
              context.go('/onboarding');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            child: const Text('Wyloguj sie'),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  String _initials(String? name) {
    if (name == null || name.isEmpty) return '?';
    final parts = name.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name[0].toUpperCase();
  }

  void _pickTime(BuildContext context, WidgetRef ref) async {
    final notif = ref.read(notificationSettingsProvider);
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: notif.reminderHour,
        minute: notif.reminderMinute,
      ),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(
            context,
          ).colorScheme.copyWith(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (time != null) {
      ref
          .read(notificationSettingsProvider.notifier)
          .update(
            (s) => s.copyWith(
              reminderHour: time.hour,
              reminderMinute: time.minute,
            ),
          );
    }
  }
}
