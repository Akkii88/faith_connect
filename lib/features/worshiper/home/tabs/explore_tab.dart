import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/post_card.dart';
import 'package:faith_connect/features/live/live_repository.dart';
import '../../live/live_viewer_screen.dart';
import '../providers/posts_provider.dart';

class ExploreTab extends ConsumerWidget {
  const ExploreTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final postsAsync = ref.watch(allPostsProvider);
    final activeStreams = ref.watch(activeStreamsProvider).asData?.value ?? [];

    return postsAsync.when(
      loading: () => Center(child: CircularProgressIndicator(color: AppColors.primary)),
      error: (err, stack) => Center(child: Text('Error: $err', style: TextStyle(color: AppColors.error))),
      data: (posts) {
        if (posts.isEmpty && activeStreams.isEmpty) {
          return Center(child: Text('No posts yet.', style: TextStyle(color: AppColors.textGrey)));
        }
        
        return ListView.builder(
          padding: const EdgeInsets.only(top: 120, bottom: 120, left: 16, right: 16),
          itemCount: posts.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) {
              if (activeStreams.isEmpty) return const SizedBox.shrink();
              return _LiveStreamsList(streams: activeStreams);
            }
            final post = posts[index - 1];
            return PostCard(
              postId: post.id,
              userName: post.userName,
              userAvatarUrl: post.userAvatarUrl,
              timeAgo: post.timeAgo,
              contentText: post.contentText,
              mediaUrl: post.mediaUrl,
              mediaType: post.mediaType,
              likesCount: post.likesCount,
              commentsCount: post.commentsCount,
              isLiked: post.isLiked,
            );
          },
        );
      },
    );
  }
}

class _LiveStreamsList extends StatelessWidget {
  final List<Map<String, dynamic>> streams;

  const _LiveStreamsList({required this.streams});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 100,
      margin: const EdgeInsets.only(bottom: 24),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: streams.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final stream = streams[index];
          return GestureDetector(
            onTap: () {
              Navigator.push(
                context, 
                MaterialPageRoute(
                  builder: (_) => LiveViewerScreen(streamData: stream),
                ),
              );
            },
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.redAccent, width: 2),
                  ),
                  child: const CircleAvatar(
                    radius: 30,
                    backgroundImage: NetworkImage('https://i.pravatar.cc/150?img=3'), 
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Live',
                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
