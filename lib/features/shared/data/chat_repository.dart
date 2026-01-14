import 'dart:io';
import 'dart:typed_data'; // Add this for Uint8List
import 'package:flutter/foundation.dart'; // Add this for debugPrint
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/models/message_model.dart';

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepository(Supabase.instance.client);
});

class ChatRepository {
  final SupabaseClient _client;

  ChatRepository(this._client);

  // Get or Create Chat ID
  Future<String> getChatId(String otherUserId) async {
    final myId = _client.auth.currentUser?.id;
    if (myId == null) throw Exception("Not logged in");

    try {
      // 1. Check if chat exists
      final response = await _client.from('chats').select()
        .or('and(user_a.eq.$myId,user_b.eq.$otherUserId),and(user_a.eq.$otherUserId,user_b.eq.$myId)')
        .maybeSingle();

      if (response != null) {
        return response['id'] as String;
      }

      // 2. Create new chat safely
      final newChat = await _client.from('chats').insert({
        'user_a': myId,
        'user_b': otherUserId,
        'last_message': 'Started a conversation',
        // 'updated_at': DateTime.now().toIso8601String(), // Removed: Column missing in DB
      }).select().single();

      return newChat['id'] as String;
    } catch (e) {
      // Fallback
       final retryResponse = await _client.from('chats').select()
        .or('and(user_a.eq.$myId,user_b.eq.$otherUserId),and(user_a.eq.$otherUserId,user_b.eq.$myId)')
        .maybeSingle();
      
      if (retryResponse != null) {
        return retryResponse['id'] as String;
      }
      throw Exception('Failed to create or finding chat: $e');
    }
  }

  Stream<List<MessageModel>> getMessages(String chatId) {
    return _client
        .from('messages')
        .stream(primaryKey: ['id'])
        .eq('chat_id', chatId)
        .order('created_at', ascending: true)
        .map((maps) => maps.map((map) => MessageModel.fromJson(map)).toList());
  }

  Future<void> sendMessage(String chatId, String content, MessageType type, {
    File? file, 
    List<int>? fileBytes,
    String? fileName,
    String? mimeType,
  }) async {
    final myId = _client.auth.currentUser?.id;
    if (myId == null) return;

    String finalContent = content;

    // Upload file if present
    if ((file != null || fileBytes != null) && (type == MessageType.audio || type == MessageType.video || type == MessageType.image)) {
        final ext = fileName?.split('.').last ?? 'bin';
        final name = fileName ?? '${DateTime.now().millisecondsSinceEpoch}_$myId.$ext';
        final path = 'chat_media/$chatId/$name';

        try {
           if (fileBytes != null) {
             await _client.storage.from('chat_media').uploadBinary(
               path, 
               Uint8List.fromList(fileBytes), 
               fileOptions: FileOptions(contentType: mimeType),
             );
           } else if (file != null) {
             await _client.storage.from('chat_media').upload(path, file);
           }
           finalContent = _client.storage.from('chat_media').getPublicUrl(path);
        } catch (e) {
            debugPrint('File upload failed: $e');
            throw Exception('File upload failed: $e');
        }
    }


    await _client.from('messages').insert({
      'chat_id': chatId,
      'sender_id': myId,
      'content': finalContent,
      'type': type.toJson(),
    });

    // Update last message in chat
    final lastMsgPreview = type == MessageType.text ? finalContent : 'Sent a ${type.name}';
    await _client.from('chats').update({
      'last_message': lastMsgPreview,
      // 'updated_at': DateTime.now().toIso8601String(), // Removed: Column missing in DB
    }).eq('id', chatId);
  }

  // Get all chats for current user
  Stream<List<Map<String, dynamic>>> getChatsStream() {
     final myId = _client.auth.currentUser?.id;
     if (myId == null) return const Stream.empty();

     return _client.from('chats').stream(primaryKey: ['id']).map((data) {
       // We need to fetch user details for user_a and user_b
       // This is complex in a stream. efficient way is to just return local data 
       // and let UI fetch profile, OR perform a join if Supabase supported it easily in stream.
       // For now, returning the raw chat data. UI will filter for "other user".
       return data.where((chat) => chat['user_a'] == myId || chat['user_b'] == myId).toList();
     });
  }

  // Helper to fetch other user details for a chat
  Future<Map<String, dynamic>?> getOtherUserProfile(String chatId, String myId) async {
       final chat = await _client.from('chats').select().eq('id', chatId).single();
       final otherId = chat['user_a'] == myId ? chat['user_b'] : chat['user_a'];
       
       final user = await _client.from('users').select().eq('id', otherId).single();
       return user;
  }
}
