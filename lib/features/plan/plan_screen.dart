import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../models/rehab_plan.dart';
import '../../providers/providers.dart';
import '../../widgets/physio_switcher.dart';

class PlanScreen extends ConsumerWidget {
  const PlanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plan = ref.watch(activePlanProvider);
    final completions = ref.watch(completionsProvider);
    final patient = ref.watch(sessionProvider);
    final physio = ref.watch(activePhysioProvider);

    final today = DateTime.now();
    final doneToday = plan == null
        ? 0
        : completions
              .where(
                (c) =>
                    _isSameDay(c.completedAt, today) &&
                    plan.exercises.any((ex) => ex.id == c.exerciseId),
              )
              .length;
    final total = plan?.exercises.length ?? 0;
    final pct = total == 0 ? 0.0 : doneToday / total;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Moj plan'),
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          const PhysioSwitcherBar(),
          Expanded(
            child: plan == null
                ? _NoPlan(physioName: physio.fullName)
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      _PlanHeader(
                        plan: plan,
                        dayPct: pct,
                        doneToday: doneToday,
                        total: total,
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Cwiczenia na dzis',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      for (final ex in plan.exercises)
                        _ExerciseCard(
                          exercise: ex,
                          isDone: ref
                              .read(completionsProvider.notifier)
                              .isDoneToday(ex.id),
                          onToggle: () {
                            final notifier = ref.read(
                              completionsProvider.notifier,
                            );
                            if (notifier.isDoneToday(ex.id)) {
                              notifier.unmarkDone(ex.id);
                            } else {
                              notifier.markDone(
                                ex.id,
                                patient?.id ?? 'pat-1',
                              );
                            }
                          },
                          onTap: () =>
                              context.push('/app/exercise/${ex.id}'),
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

class _NoPlan extends StatelessWidget {
  final String physioName;
  const _NoPlan({required this.physioName});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.fitness_center,
              size: 64,
              color: AppColors.textHint,
            ),
            const SizedBox(height: 16),
            Text(
              '$physioName nie przypisal(a) jeszcze planu rehabilitacji.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

class _PlanHeader extends StatelessWidget {
  final RehabilitationPlan plan;
  final double dayPct;
  final int doneToday;
  final int total;

  const _PlanHeader({
    required this.plan,
    required this.dayPct,
    required this.doneToday,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(plan.title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              '${_fmtDate(plan.startDate)} - ${_fmtDate(plan.endDate)}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: dayPct,
                      minHeight: 12,
                      backgroundColor: AppColors.divider,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.primary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '$doneToday/$total',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${(dayPct * 100).round()}% ukonczone dzisiaj',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  String _fmtDate(DateTime d) {
    const months = [
      'sty',
      'lut',
      'mar',
      'kwi',
      'maj',
      'cze',
      'lip',
      'sie',
      'wrz',
      'paz',
      'lis',
      'gru',
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }
}

class _ExerciseCard extends StatelessWidget {
  final Exercise exercise;
  final bool isDone;
  final VoidCallback onToggle;
  final VoidCallback onTap;

  const _ExerciseCard({
    required this.exercise,
    required this.isDone,
    required this.onToggle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.fitness_center,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exercise.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      exercise.setsRepsLabel,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              if (exercise.videoUrl != null)
                const Padding(
                  padding: EdgeInsets.only(right: 4),
                  child: Icon(
                    Icons.play_circle_outline,
                    color: AppColors.secondary,
                  ),
                ),
              IconButton(
                onPressed: onToggle,
                icon: Icon(
                  isDone ? Icons.check_circle : Icons.radio_button_unchecked,
                  color: isDone ? AppColors.success : AppColors.textHint,
                  size: 32,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
