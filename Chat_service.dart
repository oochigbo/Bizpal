import 'package:supabase_flutter/supabase_flutter.dart';

class ChatService {
  final supabase = Supabase.instance.client;

  // Send message
  Future<void> sendMessage(String receiverId, String message) async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    await supabase.from('messages').insert({
      'sender_id': user.id,
      'receiver_id': receiverId,
      'message': message.trim(), // <-- CORRECTED: na 'message' no be 'content'
    });
  }

  // Get messages between 2 people
  Stream<List<Map<String, dynamic>>> getMessages(
      String userId1, String userId2) {
    return supabase
        .from('messages')
        .stream(primaryKey: ['id'])
        .order('created_at')
        .map((data) => data
            .where((msg) =>
                (msg['sender_id'] == userId1 &&
                    msg['receiver_id'] == userId2) ||
                (msg['sender_id'] == userId2 &&
                    msg['receiver_id'] == userId1))
            .toList());
  }
}
