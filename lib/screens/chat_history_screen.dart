import 'package:flutter/material.dart';
import '../theme.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:super_ai/common/custom_toast.dart';
import '../controllers/chat_controller.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/chat_session_model.dart';

class ChatHistoryScreen extends StatefulWidget {
  const ChatHistoryScreen({super.key});

  @override
  State<ChatHistoryScreen> createState() => _ChatHistoryScreenState();
}

class _ChatHistoryScreenState extends State<ChatHistoryScreen> {
  String _search = '';

  String formatChatSessionTime(DateTime time) {
    final now = DateTime.now();
    final difference = now.difference(time);
    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} min ago';
    } else if (difference.inHours < 24 && now.day == time.day) {
      return '${difference.inHours} hour${difference.inHours > 1 ? 's' : ''} ago';
    } else if (now.difference(time).inDays == 1 ||
        (now.day - time.day == 1 &&
            now.month == time.month &&
            now.year == time.year)) {
      return 'Yesterday, ${DateFormat('h:mm a').format(time)}';
    } else {
      return DateFormat('yMMMd, h:mm a').format(time);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = AppTheme.colors;
    final user = FirebaseAuth.instance.currentUser;
    final userId = user?.uid;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Search conversations...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: colorScheme.surface,
              contentPadding: const EdgeInsets.symmetric(
                vertical: 0,
                horizontal: 12,
              ),
            ),
            onChanged: (v) => setState(() => _search = v.trim().toLowerCase()),
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: userId == null
                ? const Stream.empty()
                : FirebaseFirestore.instance
                      .collection('chat_sessions')
                      .where('userId', isEqualTo: userId)
                      .orderBy('timestamp', descending: true)
                      .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return _buildEmptyState(colorScheme);
              }

              final sessions = snapshot.data!.docs
                  .map((doc) => ChatSessionModel.fromFirestore(doc))
                  .where((session) {
                    final title = session.title.toLowerCase();
                    return _search.isEmpty || title.contains(_search);
                  })
                  .toList();

              if (sessions.isEmpty) {
                return const Center(child: Text('No matching sessions.'));
              }

              // Group by date
              final grouped = <String, List<ChatSessionModel>>{};
              for (var session in sessions) {
                final dateKey = _getDateKey(session.timestamp);
                if (!grouped.containsKey(dateKey)) {
                  grouped[dateKey] = [];
                }
                grouped[dateKey]!.add(session);
              }

              return ListView.builder(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                itemCount: grouped.keys.length,
                itemBuilder: (context, groupIndex) {
                  final key = grouped.keys.elementAt(groupIndex);
                  final groupSessions = grouped[key]!;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 8,
                          horizontal: 4,
                        ),
                        child: Text(
                          key,
                          style: TextStyle(
                            color: colorScheme.onSurface.withValues(alpha: 0.5),
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      ...groupSessions.map(
                        (session) => _buildSessionCard(session, colorScheme),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  String _getDateKey(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final sessionDate = DateTime(date.year, date.month, date.day);

    if (sessionDate == today) return 'TODAY';
    if (sessionDate == yesterday) return 'YESTERDAY';
    if (now.difference(date).inDays < 7) return 'PREVIOUS 7 DAYS';
    return 'OLDER';
  }

  Widget _buildEmptyState(ColorScheme colorScheme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.history,
            size: 64,
            color: colorScheme.primary.withValues(alpha: 0.2),
          ),
          const SizedBox(height: 16),
          Text(
            'No history yet',
            style: TextStyle(
              color: colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSessionCard(ChatSessionModel session, ColorScheme colorScheme) {
    final isVoice = session.sessionType == 'voice';
    return Dismissible(
      key: ValueKey(session.id),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.red.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.red),
      ),
      confirmDismiss: (_) => _confirmDelete(),
      onDismissed: (_) async {
        await FirebaseFirestore.instance
            .collection('chat_sessions')
            .doc(session.id)
            .delete();
        CustomToast.showSuccess('Deleted');
      },
      child: Card(
        elevation: 0,
        color: colorScheme.surface,
        margin: const EdgeInsets.only(bottom: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: colorScheme.onSurface.withValues(alpha: 0.05),
          ),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 8,
          ),
          leading: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: (isVoice ? Colors.redAccent : colorScheme.primary)
                  .withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isVoice ? Icons.mic : Icons.chat_bubble_outline,
              color: isVoice ? Colors.redAccent : colorScheme.primary,
              size: 20,
            ),
          ),
          title: Text(
            session.title,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(
            DateFormat('h:mm a').format(session.timestamp),
            style: TextStyle(
              color: colorScheme.onSurface.withValues(alpha: 0.5),
              fontSize: 12,
            ),
          ),
          onTap: () async {
            final chatController = Get.find<ChatController>();
            await chatController.loadSessionFromFirestore(session.toMap());
            // Switch tab
            DefaultTabController.of(context).animateTo(0);
          },
        ),
      ),
    );
  }

  Future<bool> _confirmDelete() async {
    return await Get.dialog<bool>(
          AlertDialog(
            title: const Text('Delete'),
            content: const Text('Delete this conversation?'),
            actions: [
              TextButton(
                onPressed: () => Get.back(result: false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Get.back(result: true),
                child: const Text(
                  'Delete',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
        ) ??
        false;
  }
}
