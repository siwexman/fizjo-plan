import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../models/message.dart';
import '../../providers/providers.dart';

/// Overview of all conversations - one per linked physiotherapist - with the
/// last message as preview. Tapping a row opens that conversation.
class ChatListScreen extends ConsumerWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chats = ref.watch(chatSummariesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Wiadomosci'),
        automaticallyImplyLeading: false,
      ),
      body: chats.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'Brak rozmow. Dodaj fizjoterapeute w profilu.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
            )
          : ListView.separated(
              itemCount: chats.length,
              separatorBuilder: (context, index) =>
                  const Divider(height: 1, color: AppColors.divider),
              itemBuilder: (context, index) =>
                  _ChatTile(summary: chats[index]),
            ),
    );
  }
}

class _ChatTile extends StatelessWidget {
  final ChatSummary summary;
  const _ChatTile({required this.summary});

  @override
  Widget build(BuildContext context) {
    final last = summary.lastMessage;
    final hasUnread = summary.unreadCount > 0;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      tileColor: AppColors.surface,
      leading: CircleAvatar(
        radius: 24,
        backgroundColor: AppColors.primary.withValues(alpha: 0.15),
        child: const Icon(Icons.person, color: AppColors.primary),
      ),
      title: Row(
        children: [
          Expanded(
            child: Text(
              summary.physio.fullName,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (last != null)
            Text(
              _fmtTimestamp(last.sentAt),
              style: TextStyle(
                fontSize: 12,
                color: hasUnread ? AppColors.primary : AppColors.textHint,
                fontWeight: hasUnread ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
        ],
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Row(
          children: [
            Expanded(
              child: Text(
                last == null ? 'Brak wiadomosci' : _preview(last),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  color: hasUnread
                      ? AppColors.textPrimary
                      : AppColors.textSecondary,
                  fontWeight: hasUnread ? FontWeight.w600 : FontWeight.normal,
                  fontStyle: last == null ? FontStyle.italic : FontStyle.normal,
                ),
              ),
            ),
            if (hasUnread) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 7,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${summary.unreadCount}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
      onTap: () => context.go('/app/chat/${summary.physio.id}'),
    );
  }

  String _preview(Message m) {
    final body = m.imageUrl != null && m.content == '[Zdjecie]'
        ? 'Zdjecie'
        : m.content;
    return m.sender == MessageSender.patient ? 'Ty: $body' : body;
  }

  String _fmtTimestamp(DateTime d) {
    final now = DateTime.now();
    final day = DateTime(d.year, d.month, d.day);
    final today = DateTime(now.year, now.month, now.day);
    final diff = today.difference(day).inDays;

    if (diff == 0) {
      return '${d.hour.toString().padLeft(2, '0')}:'
          '${d.minute.toString().padLeft(2, '0')}';
    }
    if (diff == 1) return 'wczoraj';
    return '${d.day.toString().padLeft(2, '0')}.'
        '${d.month.toString().padLeft(2, '0')}.'
        '${d.year}';
  }
}
