import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_player/video_player.dart';

import '../../core/theme.dart';
import '../../models/rehab_plan.dart';
import '../../providers/providers.dart';

class ExerciseDetailScreen extends ConsumerStatefulWidget {
  final String exerciseId;
  const ExerciseDetailScreen({super.key, required this.exerciseId});

  @override
  ConsumerState<ExerciseDetailScreen> createState() =>
      _ExerciseDetailScreenState();
}

class _ExerciseDetailScreenState extends ConsumerState<ExerciseDetailScreen> {
  VideoPlayerController? _videoController;
  ChewieController? _chewieController;
  bool _videoInitialized = false;
  bool _isVideo = false;

  @override
  void initState() {
    super.initState();
    final exercise = _findExercise(ref.read(plansProvider), widget.exerciseId);
    if (exercise.videoUrl != null) {
      _isVideo = true;
      _videoController = VideoPlayerController.networkUrl(
        Uri.parse(exercise.videoUrl!),
      );
      _videoController!.initialize().then((_) {
        if (!mounted) return;
        _chewieController = ChewieController(
          videoPlayerController: _videoController!,
          autoPlay: false,
          looping: false,
          showControls: true,
          materialProgressColors: ChewieProgressColors(
            playedColor: AppColors.primary,
            handleColor: AppColors.primary,
            backgroundColor: AppColors.divider,
            bufferedColor: AppColors.divider,
          ),
        );
        setState(() => _videoInitialized = true);
      });
    }
  }

  @override
  void dispose() {
    _chewieController?.dispose();
    _videoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final exercise = _findExercise(ref.watch(plansProvider), widget.exerciseId);
    final isDone = ref
        .read(completionsProvider.notifier)
        .isDoneToday(exercise.id);
    final patient = ref.watch(sessionProvider);

    return Scaffold(
      appBar: AppBar(title: Text(exercise.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_isVideo)
            _VideoSection(
              initialized: _videoInitialized,
              chewie: _chewieController,
            )
          else
            const _NoVideoPlaceholder(),
          const SizedBox(height: 20),
          _StatRow(exercise: exercise),
          const SizedBox(height: 20),
          Text('Opis', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(
            exercise.description,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 28),
          SizedBox(
            height: 54,
            child: ElevatedButton.icon(
              onPressed: () {
                final notifier = ref.read(completionsProvider.notifier);
                if (notifier.isDoneToday(exercise.id)) {
                  notifier.unmarkDone(exercise.id);
                } else {
                  notifier.markDone(exercise.id, patient?.id ?? 'pat-1');
                }
                setState(() {});
              },
              icon: Icon(
                isDone ? Icons.check_circle : Icons.check_circle_outline,
                color: Colors.white,
              ),
              label: Text(
                isDone ? 'Wykonano - cofnij' : 'Oznacz jako wykonane',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Exercise _findExercise(List<RehabilitationPlan> plans, String exerciseId) {
  for (final plan in plans) {
    for (final exercise in plan.exercises) {
      if (exercise.id == exerciseId) return exercise;
    }
  }
  throw StateError('Exercise $exerciseId not found in any plan');
}

class _VideoSection extends StatelessWidget {
  final bool initialized;
  final ChewieController? chewie;
  const _VideoSection({required this.initialized, required this.chewie});

  @override
  Widget build(BuildContext context) {
    if (!initialized) {
      return AspectRatio(
        aspectRatio: 16 / 9,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.black12,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Center(child: CircularProgressIndicator()),
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: AspectRatio(
        aspectRatio: chewie!.videoPlayerController.value.aspectRatio,
        child: Chewie(controller: chewie!),
      ),
    );
  }
}

class _NoVideoPlaceholder extends StatelessWidget {
  const _NoVideoPlaceholder();

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.videocam_off, size: 48, color: AppColors.textHint),
            SizedBox(height: 8),
            Text(
              'Brak filmu instruktazowego',
              style: TextStyle(color: AppColors.textHint),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  final Exercise exercise;
  const _StatRow({required this.exercise});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      children: [
        _StatChip(icon: Icons.repeat, label: exercise.setsRepsLabel),
        _StatChip(
          icon: Icons.timer,
          label:
              '${exercise.duration.inMinutes}:${(exercise.duration.inSeconds % 60).toString().padLeft(2, '0')}',
        ),
      ],
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _StatChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
