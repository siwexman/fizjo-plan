import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../core/theme.dart';
import '../../models/rehab_plan.dart';
import '../../providers/providers.dart';
import '../../widgets/physio_switcher.dart';

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plan = ref.watch(activePlanProvider);
    final completions = ref.watch(completionsProvider);
    final completedDays = ref
        .read(completionsProvider.notifier)
        .completedDays();

    final totalExercises = plan?.exercises.length ?? 0;
    final totalCompletions = completions.length;
    final planDaysElapsed = plan == null
        ? 0
        : DateTime.now().difference(plan.startDate).inDays + 1;
    final planTotalDays = plan?.totalDays ?? 0;
    final planDaysElapsedClamped = planDaysElapsed.clamp(0, planTotalDays);
    final overallPct = planTotalDays == 0
        ? 0.0
        : planDaysElapsedClamped / planTotalDays;

    final today = DateTime.now();
    final doneToday = completions
        .where((c) => _isSameDay(c.completedAt, today))
        .length;
    final todayPct = totalExercises == 0 ? 0.0 : doneToday / totalExercises;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Postepy'),
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          const PhysioSwitcherBar(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _StatGrid(
                  todayPct: todayPct,
                  doneToday: doneToday,
                  totalExercises: totalExercises,
                  overallPct: overallPct,
                  totalCompletions: totalCompletions,
                  planDaysElapsed: planDaysElapsedClamped,
                  planTotalDays: planTotalDays,
                ),
                const SizedBox(height: 20),
                Text(
                  'Historia treningow',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                _CalendarCard(
                  completedDays: completedDays,
                  completions: completions,
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

class _StatGrid extends StatelessWidget {
  final double todayPct;
  final int doneToday;
  final int totalExercises;
  final double overallPct;
  final int totalCompletions;
  final int planDaysElapsed;
  final int planTotalDays;

  const _StatGrid({
    required this.todayPct,
    required this.doneToday,
    required this.totalExercises,
    required this.overallPct,
    required this.totalCompletions,
    required this.planDaysElapsed,
    required this.planTotalDays,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.1,
      children: [
        _StatCard(
          icon: Icons.today,
          title: 'Dzis',
          value: '${(todayPct * 100).round()}%',
          subtitle: '$doneToday z $totalExercises cwiczen',
          color: AppColors.primary,
        ),
        _StatCard(
          icon: Icons.trending_up,
          title: 'Ogolny postep',
          value: '${(overallPct * 100).round()}%',
          subtitle: 'Dzien $planDaysElapsed / $planTotalDays',
          color: AppColors.secondary,
        ),
        _StatCard(
          icon: Icons.check_circle,
          title: 'Wykonane cwiczenia',
          value: '$totalCompletions',
          subtitle: 'Lacznie od startu',
          color: AppColors.success,
        ),
        _StatCard(
          icon: Icons.event,
          title: 'Dni planu',
          value: '$planDaysElapsed',
          subtitle: 'z $planTotalDays dni',
          color: AppColors.accent,
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final String subtitle;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const Spacer(),
            Text(
              value,
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 12, color: AppColors.textHint),
            ),
          ],
        ),
      ),
    );
  }
}

class _CalendarCard extends ConsumerStatefulWidget {
  final Set<DateTime> completedDays;
  final List completions;

  const _CalendarCard({required this.completedDays, required this.completions});

  @override
  ConsumerState<_CalendarCard> createState() => _CalendarCardState();
}

class _CalendarCardState extends ConsumerState<_CalendarCard> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final firstDay = now.subtract(const Duration(days: 90));
    final lastDay = now.add(const Duration(days: 14));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            TableCalendar(
              firstDay: firstDay,
              lastDay: lastDay,
              focusedDay: _focusedDay,
              locale: 'pl_PL',
              startingDayOfWeek: StartingDayOfWeek.monday,
              selectedDayPredicate: (day) =>
                  _selectedDay != null && _isSameDay(day, _selectedDay!),
              onDaySelected: (selected, focused) {
                setState(() {
                  _selectedDay = selected;
                  _focusedDay = focused;
                });
              },
              onPageChanged: (focused) => _focusedDay = focused,
              calendarBuilders: CalendarBuilders(
                defaultBuilder: (context, day, focusedDay) {
                  final isCompleted = widget.completedDays.any(
                    (d) => _isSameDay(d, day),
                  );
                  if (isCompleted) {
                    return Container(
                      margin: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '${day.day}',
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    );
                  }
                  return null;
                },
                todayBuilder: (context, day, focusedDay) {
                  final isCompleted = widget.completedDays.any(
                    (d) => _isSameDay(d, day),
                  );
                  return Container(
                    margin: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.primary, width: 2),
                      color: isCompleted ? AppColors.primary : null,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '${day.day}',
                        style: TextStyle(
                          color: isCompleted ? Colors.white : AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            if (_selectedDay != null) ...[
              const Divider(height: 32),
              _SelectedDayInfo(
                day: _selectedDay!,
                completions: widget.completions,
              ),
            ],
          ],
        ),
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

class _SelectedDayInfo extends ConsumerWidget {
  final DateTime day;
  final List completions;

  const _SelectedDayInfo({required this.day, required this.completions});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plans = ref.watch(plansProvider);
    final dayCompletions = completions
        .where((c) => _isSameDay(c.completedAt, day))
        .toList();

    if (dayCompletions.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(
          'Brak wykonanych cwiczen tego dnia',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Wykonane cwiczenia (${dayCompletions.length}):',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        for (final c in dayCompletions)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                const Icon(
                  Icons.check_circle,
                  color: AppColors.success,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(_exerciseName(plans, c.exerciseId)),
                ),
              ],
            ),
          ),
      ],
    );
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

String _exerciseName(List<RehabilitationPlan> plans, String exerciseId) {
  for (final plan in plans) {
    for (final exercise in plan.exercises) {
      if (exercise.id == exerciseId) return exercise.name;
    }
  }
  return 'Cwiczenie';
}
