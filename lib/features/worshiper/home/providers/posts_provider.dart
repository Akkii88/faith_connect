import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';
import '../../../../core/models/post_model.dart';
import '../../../shared/data/post_repository.dart';
import '../../../auth/auth_repository.dart'; // Correct relative path

// Real Data Provider (Replaces Dummy)
// Now returns AsyncValue<List<PostModel>> because it's a Stream from Supabase
final allPostsProvider = StreamProvider<List<PostModel>>((ref) {
  return ref.watch(postRepositoryProvider).getPostsStream();
});

// Saved Post IDs Notifier (Riverpod 2.0)
class SavedPostsNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() {
    // Watch auth state to reload when user changes
    final user = ref.watch(authRepositoryProvider).currentUser;
    if (user != null) {
      // Load saved posts asynchronously
      _loadSavedPosts(user.id);
    }
    return {};
  }

  Future<void> _loadSavedPosts(String userId) async {
    final savedIds = await ref.read(postRepositoryProvider).fetchSavedPostIds(userId);
    state = savedIds.toSet();
  }

  Future<void> toggleSave(String postId) async {
    final user = ref.read(authRepositoryProvider).currentUser;
    if (user == null) return;

    // Optimistic Update
    final isAlreadySaved = state.contains(postId);
    if (isAlreadySaved) {
      state = {...state}..remove(postId);
    } else {
      state = {...state}..add(postId);
    }

    // Persist to DB
    try {
      await ref.read(postRepositoryProvider).toggleSavedPost(user.id, postId);
    } catch (e) {
      // Revert on error
      if (isAlreadySaved) {
        state = {...state}..add(postId);
      } else {
        state = {...state}..remove(postId);
      }
      debugPrint('Error saving post: $e');
      rethrow; // Rethrow so UI can show error
    }
  }

  bool isSaved(String postId) => state.contains(postId);
}

final savedPostIdsProvider = NotifierProvider<SavedPostsNotifier, Set<String>>(SavedPostsNotifier.new);

// Saved Posts List Provider (Derived)
final savedPostsProvider = Provider<List<PostModel>>((ref) {
  final allPostsAsync = ref.watch(allPostsProvider);
  final savedIds = ref.watch(savedPostIdsProvider);
  
  // Return empty if loading/error, or filter if data available
  return allPostsAsync.when(
    data: (posts) => posts.where((post) => savedIds.contains(post.id)).toList(),
    loading: () => [],
    error: (_, __) => [],
  );
});
