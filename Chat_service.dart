
import 'package:supabase_flutter/supabase_flutter.dart';

class ChatService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Send a message
  Future<void> sendMessage({
    required String receiverId,
    required String message,
  }) async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Please log in to send messages.');
    }

    if (message.trim().isEmpty) return;

    await _supabase.from('messages').insert({
      'sender_id': user.id,
      'receiver_id': receiverId,
      'content': message.trim(),
    });
  }

  // Receive messages and load conversation history
  Stream<List<Map<String, dynamic>>> getMessages(
    String otherUserId,
  ) {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Please log in to view messages.');
    }

    return _supabase
        .from('messages')
        .stream(primaryKey: ['id'])
        .order('created_at')
        .map((rows) {
          return rows.where((message) {
            final sentByMe =
                message['sender_id'] == user.id &&
                message['receiver_id'] == otherUserId;

            final sentToMe =
                message['sender_id'] == otherUserId &&
                message['receiver_id'] == user.id;

            return sentByMe || sentToMe;
          }).toList();
        });
  }
}
