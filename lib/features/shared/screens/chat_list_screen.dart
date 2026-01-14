import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_gradients.dart';
import '../../../../shared/widgets/glass_container.dart';
import '../../auth/auth_repository.dart';
import '../data/chat_repository.dart';
import 'chat_screen.dart';

class ChatListScreen extends ConsumerWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chatsAsync = ref.watch(chatListStreamProvider);
    final myId = ref.watch(authRepositoryProvider).currentUser?.id;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Messages', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          Container(decoration: const BoxDecoration(gradient: AppGradients.mainBackground)),
          
          chatsAsync.when(
            data: (chats) {
              if (chats.isEmpty) {
                return const Center(
                  child: Text(
                    'No messages yet.',
                    style: TextStyle(color: Colors.white70),
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.only(top: 100, left: 16, right: 16, bottom: 20),
                itemCount: chats.length,
                itemBuilder: (context, index) {
                  final chat = chats[index];
                  return _ChatItem(chat: chat, myId: myId ?? '');
                },
              );
            },
            loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
            error: (e, s) => Center(child: Text('Error: $e', style: const TextStyle(color: Colors.white))),
          ),
        ],
      ),
    );
  }
}

final chatListStreamProvider = StreamProvider<List<Map<String, dynamic>>>((ref) {
  return ref.watch(chatRepositoryProvider).getChatsStream();
});

class _ChatItem extends ConsumerWidget {
  final Map<String, dynamic> chat;
  final String myId;

  const _ChatItem({required this.chat, required this.myId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chatId = chat['id'] as String;
    // Helper to get other user info
    // In a real app, you'd likely fetch this via a provider or store user profiles locally
    final otherUserFuture = ref.watch(chatRepositoryProvider).getOtherUserProfile(chatId, myId);

    return FutureBuilder<Map<String, dynamic>?>(
      future: otherUserFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
            return const SizedBox(height: 80, child: Center(child: CircularProgressIndicator()));
        }

        final user = snapshot.data!;
        // Handle nulls safely if user deleted or something
        final name = user['username'] ?? 'Unknown User';
        final avatar = user['avatar_url'] ?? 'https://via.placeholder.com/150';
        final lastMessage = chat['last_message'] as String? ?? '';
        final time = chat['updated_at'] != null 
            ? _formatTime(DateTime.parse(chat['updated_at'])) 
            : '';

        return GestureDetector(
          onTap: () {
             Navigator.push(
               context,
               MaterialPageRoute(
                 builder: (_) => ChatScreen(
                    otherUserId: user['id'],
                    otherUserName: name,
                    otherUserAvatar: avatar,
                 ),
               ),
             );
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            child: GlassContainer(
               padding: const EdgeInsets.all(12),
               child: Row(
                 children: [
                   CircleAvatar(
                     radius: 25,
                     backgroundImage: NetworkImage(avatar),
                   ),
                   const SizedBox(width: 16),
                   Expanded(
                     child: Column(
                       crossAxisAlignment: CrossAxisAlignment.start,
                       children: [
                         Row(
                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
                           children: [
                             Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                             Text(time, style: const TextStyle(color: Colors.white54, fontSize: 12)),
                           ],
                         ),
                         const SizedBox(height: 4),
                         Text(
                           lastMessage,
                           maxLines: 1,
                           overflow: TextOverflow.ellipsis,
                           style: const TextStyle(color: Colors.white70),
                         ),
                       ],
                     ),
                   ),
                 ],
               ),
            ),
          ),
        );
      },
    );
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    if (now.difference(time).inDays == 0) {
      return "${time.hour}:${time.minute.toString().padLeft(2, '0')}";
    } else {
      return "${time.month}/${time.day}";
    }
  }
}
