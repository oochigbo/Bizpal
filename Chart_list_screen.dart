
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'chat_screen.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  final SupabaseClient supabase = Supabase.instance.client;

  static const Color purple = Color(0xFF7C3AED);
  static const Color background = Color(0xFFF7F5FC);

  late Future<List<Map<String, dynamic>>> _conversationsFuture;

  @override
  void initState() {
    super.initState();
    _conversationsFuture = _loadConversations();
  }

  // Load conversations belonging to the logged-in user.
  Future<List<Map<String, dynamic>>> _loadConversations() async {
    final currentUser = supabase.auth.currentUser;

    if (currentUser == null) {
      throw Exception('Please log in to view your chats.');
    }

    final userId = currentUser.id;

    // Find conversations where this user is a participant.
    final participantRows = await supabase
        .from('chat_participants')
        .select('conversation_id')
        .eq('user_id', userId);

    final conversationIds = participantRows
        .map((row) => row['conversation_id'].toString())
        .toSet()
        .toList();

    if (conversationIds.isEmpty) {
      return [];
    }

    // Load conversation details.
    final conversationRows = await supabase
        .from('chat_conversations')
        .select('id, conversation_type, created_by, created_at')
        .inFilter('id', conversationIds)
        .order('created_at', ascending: false);

    // Load all participants in these conversations.
    final allParticipants = await supabase
        .from('chat_participants')
        .select('conversation_id, user_id, business_id')
        .inFilter('conversation_id', conversationIds);

    // Find other users in the conversations.
    final otherUserIds = allParticipants
        .map((row) => row['user_id'].toString())
        .where((id) => id != userId)
        .toSet()
        .toList();

    // Load names from the profiles table.
    Map<String, String> names = {};

    if (otherUserIds.isNotEmpty) {
      final profileRows = await supabase
          .from('profiles')
          .select('id, full_name')
          .inFilter('id', otherUserIds);

      for (final profile in profileRows) {
        names[profile['id'].toString()] =
            profile['full_name']?.toString() ?? 'Bizpal User';
      }
    }

    // Load messages for these conversations.
    final messageRows = await supabase
        .from('chat_messages')
        .select(
          'conversation_id, sender_id, message_text, chat_at',
        )
        .inFilter('conversation_id', conversationIds)
        .order('chat_at', ascending: false);

    // Keep only the latest message for each conversation.
    final latestMessages = <String, Map<String, dynamic>>{};

    for (final message in messageRows) {
      final id = message['conversation_id'].toString();

      if (!latestMessages.containsKey(id)) {
        latestMessages[id] =
            Map<String, dynamic>.from(message);
      }
    }

    // Prepare the conversation list.
    final result = <Map<String, dynamic>>[];

    for (final conversation in conversationRows) {
      final conversationId = conversation['id'].toString();

      final participants = allParticipants.where(
        (row) =>
            row['conversation_id'].toString() == conversationId,
      );

      final otherNames = participants
          .where((row) => row['user_id'].toString() != userId)
          .map((row) =>
              names[row['user_id'].toString()] ?? 'Bizpal User')
          .toList();

      final contactName = otherNames.isEmpty
          ? 'Bizpal Conversation'
          : otherNames.join(', ');

      result.add({
        'conversation_id': conversationId,
        'contact_name': contactName,
        'conversation_type':
            conversation['conversation_type']?.toString() ?? 'private',
        'latest_message': latestMessages[conversationId],
      });
    }

    return result;
  }

  // Refresh the conversation list.
  Future<void> _refresh() async {
    setState(() {
      _conversationsFuture = _loadConversations();
    });

    await _conversationsFuture;
  }

  String _formatTime(dynamic value) {
    if (value == null) return '';

    final date = DateTime.tryParse(value.toString());

    if (date == null) return '';

    final localDate = date.toLocal();
    final now = DateTime.now();

    if (localDate.year == now.year &&
        localDate.month == now.month &&
        localDate.day == now.day) {
      final hour = localDate.hour % 12 == 0
          ? 12
          : localDate.hour % 12;
      final minute = localDate.minute.toString().padLeft(2, '0');
      final period = localDate.hour >= 12 ? 'PM' : 'AM';

      return '$hour:$minute $period';
    }

    return '${localDate.day}/${localDate.month}/${localDate.year}';
  }

  void _openChat(Map<String, dynamic> conversation) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatScreen(
          conversationId:
              conversation['conversation_id'].toString(),
          contactName: conversation['contact_name'].toString(),
        ),
      ),
    ).then((_) {
      _refresh();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,

      appBar: AppBar(
        backgroundColor: purple,
        foregroundColor: Colors.white,
        elevation: 2,
        title: const Text(
          'Bizpal Chats',
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh chats',
          ),
        ],
      ),

      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _conversationsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: purple,
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 45,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Could not load your chats.',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.black54),
                    ),
                    const SizedBox(height: 15),
                    ElevatedButton(
                      onPressed: _refresh,
                      child: const Text('Try Again'),
                    ),
                  ],
                ),
              ),
            );
          }

          final conversations = snapshot.data ?? [];

          if (conversations.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 130),
                  Icon(
                    Icons.chat_bubble_outline,
                    size: 75,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 18),
                  Center(
                    child: Text(
                      'No conversations yet',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: Colors.black54,
                      ),
                    ),
                  ),
                  SizedBox(height: 8),
                  Center(
                    child: Text(
                      'Your conversations will appear here.',
                      style: TextStyle(color: Colors.black45),
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: conversations.length,
              separatorBuilder: (_, __) => const Divider(
                height: 1,
                indent: 78,
              ),
              itemBuilder: (context, index) {
                final conversation = conversations[index];

                final latestMessage =
                    conversation['latest_message']
                        as Map<String, dynamic>?;

                final preview = latestMessage?['message_text']
                        ?.toString() ??
                    'Start a conversation';

                final time = _formatTime(
                  latestMessage?['chat_at'],
                );

                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),

                  leading: const CircleAvatar(
                    radius: 27,
                    backgroundColor: Color(0xFFEDE4FF),
                    child: Icon(
                      Icons.person,
                      color: purple,
                      size: 28,
                    ),
                  ),

                  title: Text(
                    conversation['contact_name'].toString(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),

                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      preview,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 13,
                      ),
                    ),
                  ),

                  trailing: Text(
                    time,
                    style: const TextStyle(
                      color: Colors.black45,
                      fontSize: 11,
                    ),
                  ),

                  onTap: () => _openChat(conversation),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
