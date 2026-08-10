import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../models/appointment.dart';
import '../../providers/providers.dart';
import '../../widgets/physio_switcher.dart';

class AppointmentsScreen extends ConsumerWidget {
  const AppointmentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appointments = ref.watch(activePhysioAppointmentsProvider);
    final slots = ref.watch(activePhysioAvailableSlotsProvider);

    final upcoming = appointments.where((a) => a.isUpcoming).toList()
      ..sort((a, b) => a.start.compareTo(b.start));
    final past =
        appointments
            .where((a) => a.isPast && a.status != AppointmentStatus.cancelled)
            .toList()
          ..sort((a, b) => b.start.compareTo(a.start));

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Wizyty'),
          automaticallyImplyLeading: false,
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Nadchodzace'),
              Tab(text: 'Umow wizyte'),
            ],
          ),
        ),
        body: Column(
          children: [
            const PhysioSwitcherBar(),
            Expanded(
              child: TabBarView(
                children: [
                  _UpcomingTab(upcoming: upcoming, past: past),
                  _BookTab(slots: slots),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UpcomingTab extends ConsumerWidget {
  final List<Appointment> upcoming;
  final List<Appointment> past;

  const _UpcomingTab({required this.upcoming, required this.past});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (upcoming.isEmpty)
          const _EmptyState(
            icon: Icons.event_available,
            text: 'Brak nadchodzacych wizyt. Umow wizyte w zakladce obok.',
          )
        else ...[
          Text(
            'Nadchodzace wizyty',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          for (final a in upcoming)
            _AppointmentCard(
              appointment: a,
              onCancel: () => _confirmCancel(context, ref, a),
            ),
        ],
        if (past.isNotEmpty) ...[
          const SizedBox(height: 24),
          Text('Historia wizyt', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          for (final a in past)
            _AppointmentCard(appointment: a, onCancel: null),
        ],
      ],
    );
  }

  void _confirmCancel(BuildContext context, WidgetRef ref, Appointment a) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Odwolaj wizyte'),
        content: Text(
          'Czy na pewno chcesz odwolac wizyte ${_fmtDate(a.start)} o godz ${_fmtTime(a.start)}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Nie'),
          ),
          TextButton(
            onPressed: () {
              ref.read(appointmentsProvider.notifier).cancel(a.id);
              Navigator.pop(ctx);
            },
            child: const Text('Tak, odwolaj'),
          ),
        ],
      ),
    );
  }
}

class _BookTab extends ConsumerWidget {
  final List<Appointment> slots;
  const _BookTab({required this.slots});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (slots.isEmpty) {
      return const _EmptyState(
        icon: Icons.event_busy,
        text: 'Brak dostepnych terminow.',
      );
    }

    // Group slots by day.
    final grouped = <String, List<Appointment>>{};
    for (final s in slots) {
      final key = _fmtDate(s.start);
      grouped.putIfAbsent(key, () => []).add(s);
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final entry in grouped.entries) ...[
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 8),
            child: Text(
              entry.key,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final slot in entry.value)
                ActionChip(
                  label: Text(
                    _fmtTime(slot.start),
                    style: const TextStyle(fontSize: 15),
                  ),
                  backgroundColor: AppColors.primary.withValues(alpha: 0.08),
                  side: const BorderSide(color: AppColors.primary, width: 1),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  onPressed: () => _confirmBook(context, ref, slot),
                ),
            ],
          ),
        ],
        const SizedBox(height: 24),
      ],
    );
  }

  void _confirmBook(BuildContext context, WidgetRef ref, Appointment slot) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Potwierdz rezerwacje'),
        content: Text(
          'Czy chcesz zarezerwowac wizyte ${_fmtDate(slot.start)} o godz ${_fmtTime(slot.start)}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Anuluj'),
          ),
          TextButton(
            onPressed: () {
              ref.read(appointmentsProvider.notifier).book(slot);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Zarezerwowano: ${_fmtDate(slot.start)} ${_fmtTime(slot.start)}',
                  ),
                  backgroundColor: AppColors.success,
                ),
              );
            },
            child: const Text('Rezerwuj'),
          ),
        ],
      ),
    );
  }
}

class _AppointmentCard extends StatelessWidget {
  final Appointment appointment;
  final VoidCallback? onCancel;

  const _AppointmentCard({required this.appointment, this.onCancel});

  @override
  Widget build(BuildContext context) {
    final isCompleted = appointment.status == AppointmentStatus.completed;
    final isCancelled = appointment.status == AppointmentStatus.cancelled;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color:
                    (isCompleted
                            ? AppColors.success
                            : isCancelled
                            ? AppColors.error
                            : AppColors.primary)
                        .withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                isCompleted
                    ? Icons.check
                    : isCancelled
                    ? Icons.close
                    : Icons.event,
                color: isCompleted
                    ? AppColors.success
                    : isCancelled
                    ? AppColors.error
                    : AppColors.primary,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _fmtDate(appointment.start),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${_fmtTime(appointment.start)} - ${_fmtTime(appointment.end)}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  if (isCompleted)
                    const Text(
                      'Zakonczona',
                      style: TextStyle(color: AppColors.success, fontSize: 13),
                    )
                  else if (isCancelled)
                    const Text(
                      'Odwolana',
                      style: TextStyle(color: AppColors.error, fontSize: 13),
                    ),
                ],
              ),
            ),
            if (onCancel != null)
              TextButton(
                onPressed: onCancel,
                child: const Text(
                  'Odwolaj',
                  style: TextStyle(color: AppColors.error),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String text;
  const _EmptyState({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: AppColors.textHint),
            const SizedBox(height: 16),
            Text(
              text,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

String _fmtDate(DateTime d) {
  const months = [
    'stycznia',
    'lutego',
    'marca',
    'kwietnia',
    'maja',
    'czerwca',
    'lipca',
    'sierpnia',
    'wrzesnia',
    'pazdziernika',
    'listopada',
    'grudnia',
  ];
  return '${d.day} ${months[d.month - 1]}';
}

String _fmtTime(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
