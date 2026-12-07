
import 'package:supabase_flutter/supabase_flutter.dart';

class ChatService {
  final SupabaseClient supabase = Supabase.instance.client;

  // Get the currently logged-in user's ID
  String get currentUserId {
    final user = supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Please log in first.');
    }

    return user.id;
  }

  // Send a message
  Future<void> sendMessage({
    required String receiverId,
    required String message,
  }) async {
    final userId = currentUserId;
    final trimmedMessage = message.trim();

    if (trimmedMessage.isEmpty) return;

    await supabase.from('messages').insert({
      'sender_id': userId,
      'receiver_id': receiverId,
      'message': trimmedMessage,
    });
  }

  // Retrieve messages between two users
  Stream<List<Map<String, dynamic>>> getMessages(
    String otherUserId,
  ) {
    final userId = currentUserId;

    return supabase
        .from('messages')
        .stream(primaryKey: ['id'])
        .order('created_at')
        .map((rows) {
          return rows.where((message) {
            final sender = message['sender_id'].toString();
            final receiver = message['receiver_id'].toString();

            return (sender == userId &&
                    receiver == otherUserId) ||
                (sender == otherUserId &&
                    receiver == userId);
          }).toList();
        });
  }
}
