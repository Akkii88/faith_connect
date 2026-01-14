import 'dart:typed_data'; // Keeps typed_data for Uint8List which is web safe
// Removed dart:io import to prevent web issues
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/models/post_model.dart';
import '../../../../core/constants/assets.dart';

// Provider for PostRepository
final postRepositoryProvider = Provider<PostRepository>((ref) {
  return PostRepository(Supabase.instance.client);
});

// Stream provider for real-time posts
final realPostsProvider = StreamProvider<List<PostModel>>((ref) {
  return ref.watch(postRepositoryProvider).getPostsStream();
});

class PostRepository {
  final SupabaseClient _client;

  PostRepository(this._client);

  // Fetch posts stream (Real-time)
  Stream<List<PostModel>> getPostsStream() {
    return _client
        .from('posts')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false)
        .map((data) {
          return data.map((json) => _mapToPostModel(json)).toList();
        });
  }

  // Create a new post with optional media (image or video)
  Future<void> createPost({
    required String userId,
    required String userName,
    required String userAvatar,
    required String contentText,
    dynamic mediaFile, // Changed from File? to dynamic to avoid dart:io dependency
    Uint8List? mediaBytes, // New for web
    String? mediaType, // "image" or "video"
  }) async {
    String? mediaUrl;

    // Upload media if present
    if ((mediaFile != null || mediaBytes != null) && mediaType != null) {
      final ext = mediaType == 'video' ? 'mp4' : 'png'; // Simplified ext logic for robustness
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.$ext';
      final path = 'post_media/$userId/$fileName';

      try {
        if (mediaBytes != null) {
          // Web Upload
           await _client.storage.from('post_media').uploadBinary(
            path, 
            mediaBytes,
            fileOptions: FileOptions(contentType: mediaType == 'video' ? 'video/$ext' : 'image/$ext')
          );
        } else if (mediaFile != null) {
          // Mobile Upload
          await _client.storage.from('post_media').upload(
             path, 
             mediaFile as dynamic, // Cast to dynamic or File if we import it conditionally, but dynamic works for Supabase upload
             fileOptions: FileOptions(contentType: mediaType == 'video' ? 'video/$ext' : 'image/$ext')
          );
        }
        mediaUrl = _client.storage.from('post_media').getPublicUrl(path);
      } catch (e) {
        debugPrint('Media upload failed: $e');
        // Rethrow or handle? For now let's log it so we know.
      }
    }

    // Insert Post Data
    await _client.from('posts').insert({
      'user_id': userId,
      'content_text': contentText,
      'media_url': mediaUrl ?? '',
      'media_type': mediaType ?? '',
      'likes_count': 0,
      'username': userName, // Denormalized for easy display
      'user_avatar': userAvatar,
    });
  }

  // Delete a post
  Future<void> deletePost(String postId) async {
    try {
      final response = await _client.from('posts').delete().eq('id', postId).select();
      if ((response as List).isEmpty) {
        throw Exception('Permission denied or post not found. (Check RLS policies)');
      }
    } catch (e) {
      debugPrint('Error deleting post: $e');
      rethrow;
    }
  }

  // Helper mapper (Supabase JSON -> PostModel)
  PostModel _mapToPostModel(Map<String, dynamic> json) {
    return PostModel(
      id: json['id'] ?? '',
      userId: json['user_id'] ?? '',
      userName: json['username'] ?? 'Anonymous',
      userAvatarUrl: json['user_avatar'] ?? Assets.defaultAvatar,
      timeAgo: _calculateTimeAgo(DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now()),
      contentText: json['content_text'] ?? '',
      mediaUrl: (json['media_url'] != null && json['media_url'].isNotEmpty) ? json['media_url'] : null,
      mediaType: (json['media_type'] != null && json['media_type'].isNotEmpty) ? json['media_type'] : null,
      likesCount: json['likes_count'] ?? 0,
      commentsCount: 0,
      isLiked: false,
    );
  }

  // Fetch saved post IDs for a user
  Future<List<String>> fetchSavedPostIds(String userId) async {
    try {
      final response = await _client
          .from('saved_posts')
          .select('post_id')
          .eq('user_id', userId);
      return (response as List).map((e) => e['post_id'] as String).toList();
    } catch (e) {
      debugPrint('Error fetching saved posts: $e');
      return [];
    }
  }

  // Toggle save post (save if not saved, unsave if saved)
  Future<void> toggleSavedPost(String userId, String postId) async {
    try {
      // Check if already saved
      final existing = await _client
          .from('saved_posts')
          .select()
          .eq('user_id', userId)
          .eq('post_id', postId)
          .maybeSingle();

      if (existing != null) {
        // Delete
        await _client
            .from('saved_posts')
            .delete()
            .eq('user_id', userId)
            .eq('post_id', postId);
      } else {
        // Insert
        await _client.from('saved_posts').insert({
          'user_id': userId,
          'post_id': postId,
        });
      }
    } catch (e) {
      debugPrint('Error toggling saved post: $e');
      rethrow;
    }
  }

  String _calculateTimeAgo(DateTime dateTime) {
    final difference = DateTime.now().difference(dateTime);
    if (difference.inDays > 0) return '${difference.inDays}d ago';
    if (difference.inHours > 0) return '${difference.inHours}h ago';
    if (difference.inMinutes > 0) return '${difference.inMinutes}m ago';
    return 'Just now';
  }
}
