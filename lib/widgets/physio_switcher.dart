import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme.dart';
import '../models/physiotherapist.dart';
import '../providers/providers.dart';

/// Compact bar showing which physiotherapist's data (plan / chat /
/// appointments) is currently displayed. Only rendered once the patient is
/// linked to more than one physiotherapist; tapping it opens a picker to
/// switch the active one.
class PhysioSwitcherBar extends ConsumerWidget {
  const PhysioSwitcherBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final physios = ref.watch(patientPhysiosProvider);
    final active = ref.watch(activePhysioProvider);

    if (physios.length <= 1) return const SizedBox.shrink();

    return InkWell(
      onTap: () => showPhysioPicker(context, ref),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        color: AppColors.primary.withValues(alpha: 0.06),
        child: Row(
          children: [
            const Icon(
              Icons.medical_services,
              size: 18,
              color: AppColors.primary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Dane od: ${active.fullName}',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Icon(Icons.unfold_more, size: 18, color: AppColors.textHint),
          ],
        ),
      ),
    );
  }
}

/// Opens a bottom sheet letting the patient pick which linked
/// physiotherapist should be active. No-op if only one is linked.
void showPhysioPicker(BuildContext context, WidgetRef ref) {
  final physios = ref.read(patientPhysiosProvider);
  if (physios.length <= 1) return;
  final activeId = ref.read(activePhysioProvider).id;

  showModalBottomSheet<void>(
    context: context,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Wybierz fizjoterapeute',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ),
          for (final p in physios) _PhysioTile(physio: p, isActive: p.id == activeId),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
}

class _PhysioTile extends ConsumerWidget {
  final Physiotherapist physio;
  final bool isActive;

  const _PhysioTile({required this.physio, required this.isActive});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: AppColors.primary.withValues(alpha: 0.12),
        child: const Icon(Icons.person, color: AppColors.primary),
      ),
      title: Text(physio.fullName),
      subtitle: physio.clinic != null ? Text(physio.clinic!) : null,
      trailing: isActive
          ? const Icon(Icons.check_circle, color: AppColors.primary)
          : null,
      onTap: () {
        ref.read(sessionProvider.notifier).setActivePhysio(physio.id);
        Navigator.pop(context);
      },
    );
  }
}
