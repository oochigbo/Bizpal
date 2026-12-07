
import 'package:supabase_flutter/supabase_flutter.dart';

class ChatService {
  final SupabaseClient supabase = Supabase.instance.client;

  // Get the currently logged-in user's ID.
  String get currentUserId {
    final user = supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Please log in to use Bizpal chat.');
    }

    return user.id;
  }

  // ==========================================
  // 1. CREATE A NEW CONVERSATION
  // ==========================================

  Future<String> createConversation({
    required String otherUserId,
    String conversationType = 'private',
    String? myBusinessId,
    String? otherBusinessId,
  }) async {
    final userId = currentUserId;

    if (otherUserId == userId) {
      throw Exception('You cannot start a conversation with yourself.');
    }

    // Create conversation.
    final conversation = await supabase
        .from('chat_conversations')
        .insert({
          'conversation_type': conversationType,
          'created_by': userId,
        })
        .select('id')
        .single();

    final conversationId = conversation['id'].toString();

    // Add both users as participants.
    final participants = [
      {
        'conversation_id': conversationId,
        'user_id': userId,
        if (myBusinessId != null)
          'business_id': myBusinessId,
      },
      {
        'conversation_id': conversationId,
        'user_id': otherUserId,
        if (otherBusinessId != null)
          'business_id': otherBusinessId,
      },
    ];

    await supabase
        .from('chat_participants')
        .insert(participants);

    return conversationId;
  }

  // ==========================================
  // 2. ADD A PARTICIPANT
  // ==========================================

  Future<void> addParticipant({
    required String conversationId,
    required String userId,
    String? businessId,
  }) async {
    await supabase.from('chat_participants').insert({
      'conversation_id': conversationId,
      'user_id': userId,
      if (businessId != null)
        'business_id': businessId,
    });
  }

  // ==========================================
  // 3. SEND A MESSAGE
  // ==========================================

  Future<void> sendMessage({
    required String conversationId,
    required String message,
    String messageType = 'text',
    String? senderBusinessId,
    String? filePath,
    int? durationSeconds,
  }) async {
    final userId = currentUserId;
    final trimmedMessage = message.trim();

    if (trimmedMessage.isEmpty && filePath == null) {
      return;
    }

    final messageData = <String, dynamic>{
      'conversation_id': conversationId,
      'sender_id': userId,
      'message_type': messageType,
      'message_text': trimmedMessage,
      'chat_at': DateTime.now().toUtc().toIso8601String(),
    };

    if (senderBusinessId != null) {
      messageData['sender_business_id'] = senderBusinessId;
    }

    if (filePath != null) {
      messageData['file_path'] = filePath;
    }

    if (durationSeconds != null) {
      messageData['duration_seconds'] = durationSeconds;
    }

    await supabase
        .from('chat_messages')
        .insert(messageData);
  }

  // ==========================================
  // 4. LOAD EXISTING MESSAGES
  // ==========================================

  Future<List<Map<String, dynamic>>> getMessages(
    String conversationId,
  ) async {
    final response = await supabase
        .from('chat_messages')
        .select()
        .eq('conversation_id', conversationId)
        .order('chat_at', ascending: true);

    return List<Map<String, dynamic>>.from(response);
  }

  // ==========================================
  // 5. LISTEN FOR NEW MESSAGES
  // ==========================================

  Stream<List<Map<String, dynamic>>> streamMessages(
    String conversationId,
  ) {
    currentUserId; // Ensure the user is logged in.

    return supabase
        .from('chat_messages')
        .stream(primaryKey: ['id'])
        .eq('conversation_id', conversationId)
        .order('chat_at', ascending: true)
        .map(
          (messages) => messages
              .map((message) =>
                  Map<String, dynamic>.from(message))
              .toList(),
        );
  }

  // ==========================================
  // 6. GET CONVERSATION PARTICIPANTS
  // ==========================================

  Future<List<Map<String, dynamic>>> getParticipants(
    String conversationId,
  ) async {
    final response = await supabase
        .from('chat_participants')
        .select()
        .eq('conversation_id', conversationId);

    return List<Map<String, dynamic>>.from(response);
  }
}
