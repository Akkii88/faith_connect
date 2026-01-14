import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/assets.dart';
import '../../../../core/models/post_model.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_gradients.dart';
import '../../../../shared/widgets/glass_container.dart';
import '../../auth/auth_repository.dart';
import '../../worshiper/profile/widgets/profile_widgets.dart'; // Reuse components
import '../creation/create_post_screen.dart';
import '../live/live_preview_screen.dart';
import '../../worshiper/home/providers/posts_provider.dart'; // Import posts provider
import '../../shared/screens/chat_list_screen.dart';
import '../../shared/screens/edit_profile_screen.dart'; // Import Edit Profile
import '../../shared/data/post_repository.dart'; // Import PostRepository
import '../../../../shared/widgets/full_screen_video_player.dart'; // Import Video Player
import '../../shared/screens/saved_posts_screen.dart'; // Import Saved Posts Screen

import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

class LeaderDashboardScreen extends ConsumerStatefulWidget {
  const LeaderDashboardScreen({super.key});

  @override
  ConsumerState<LeaderDashboardScreen> createState() => _LeaderDashboardScreenState();
}

class _LeaderDashboardScreenState extends ConsumerState<LeaderDashboardScreen> {
  
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    
    if (image != null) {
      try {
        if (mounted) {
           ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Uploading profile picture...')),
          );
        }

        Uint8List? imageBytes;
        File? imageFile;

        if (kIsWeb) {
          imageBytes = await image.readAsBytes();
        } else {
          imageFile = File(image.path);
        }

        await ref.read(authRepositoryProvider).updateProfilePicture(
          imageFile: imageFile,
          imageBytes: imageBytes,
        );

        if (mounted) {
          // Force refresh of user data
          ref.refresh(currentUserProvider);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profile picture updated!')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Upload failed: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authRepositoryProvider).currentUser;

    return Scaffold(
      extendBodyBehindAppBar: true,
      // Removed FAB as requested
      body: Stack(
        children: [
          // Background Gradient (Leader Theme)
          Container(
            decoration: const BoxDecoration(
              gradient: AppGradients.leaderBackground,
            ),
          ),

          SafeArea(
            child: NestedScrollView(
              headerSliverBuilder: (context, innerBoxIsScrolled) {
                return [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          // Header with Alerts/Logout
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Alerts (Top Left)
                              IconButton(
                                icon: const Icon(Icons.notifications_none, color: AppColors.primary),
                                tooltip: 'Alerts',
                                onPressed: () {
                                  // Show Internal Updates
                                  showDialog(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      backgroundColor: AppColors.deepBackground,
                                      title: const Row(
                                        children: [
                                          Icon(Icons.notifications, color: AppColors.primary),
                                          SizedBox(width: 8),
                                          Text('Internal Updates', style: TextStyle(color: AppColors.textDark)),
                                        ],
                                      ),
                                      content: const Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          ListTile(
                                            leading: Icon(Icons.thumb_up, color: AppColors.success),
                                            title: Text('New activity', style: TextStyle(color: AppColors.textDark)),
                                            subtitle: Text('5 likes on your recent post.', style: TextStyle(color: AppColors.textGrey)),
                                          ),
                                        ],
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Navigator.pop(context),
                                          child: const Text('Close'),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                              
                              // Profile Info (Center)
                              Expanded(
                                child: ProfileHeader(
                                  avatarUrl: user?.userMetadata?['avatar_url'] as String? ?? Assets.defaultAvatar, 
                                  name: user?.userMetadata?['display_name'] as String? ?? 'Pastor Michael',
                                  bio: user?.userMetadata?['bio'] as String? ?? 'Shepherd at Grace Community Church.',
                                  onEditProfile: () {
                                     Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (context) => const EditProfileScreen()),
                                    );
                                  },
                                  onPickImage: _pickImage, // Connect the image picker
                                ),
                              ),
                              
                              // Logout (Top Right)
                              IconButton(
                                icon: const Icon(Icons.logout, color: AppColors.error),
                                onPressed: () async {
                                  final confirmed = await showDialog<bool>(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      backgroundColor: AppColors.deepBackground,
                                      title: const Text('Logout', style: TextStyle(color: AppColors.textDark)),
                                      content: const Text('Are you sure you want to log out?', style: TextStyle(color: AppColors.textGrey)),
                                      actions: [
                                        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                                        TextButton(
                                          onPressed: () => Navigator.pop(context, true),
                                          child: const Text('Logout', style: TextStyle(color: AppColors.error)),
                                        ),
                                      ],
                                    ),
                                  );
                                  if (confirmed == true && context.mounted) {
                                    ref.read(authRepositoryProvider).signOut();
                                  }
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),

                          // Leader Stats
                          Consumer(
                            builder: (context, ref, _) {
                              final allPosts = ref.watch(allPostsProvider).asData?.value ?? [];
                              // Real Stats: Count posts by this user
                              final myPostCount = user != null ? allPosts.where((p) => p.userId == user.id).length : 0;
                              
                              return Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const StatItem(value: '1.2k', label: 'Followers'),
                                  const SizedBox(width: 30),
                                  StatItem(value: '$myPostCount', label: 'Posts'), // Renamed Sermons -> Posts + Real Count
                                ],
                              );
                            }
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: _LeaderTimelineDelegate(),
                  ),
                ];
              },
              body: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ListView(
                  padding: const EdgeInsets.only(top: 16, bottom: 100),
                  children: [
                    // Quick Actions (3D Style)
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      alignment: Alignment.center,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center, // Center alignment
                        children: [
                          Expanded(
                            child: _DashboardActionCard(
                              icon: Icons.videocam,
                              label: 'Go Live',
                              color: Colors.redAccent,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => const LivePreviewScreen()),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 16), // Increased spacing
                          Expanded(
                            child: _DashboardActionCard(
                              icon: Icons.post_add, 
                              label: 'Post',
                              color: AppColors.primary,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => const CreatePostScreen()),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                           Expanded(
                            child: _DashboardActionCard(
                              icon: Icons.message_outlined, 
                              label: 'Messages',
                              color: AppColors.success,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => const ChatListScreen()),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Saved Posts Link
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: GlassContainer(
                        borderRadius: 12,
                        child: ListTile(
                          leading: const Icon(Icons.bookmark, color: AppColors.accent),
                          title: const Text('Saved Posts', style: TextStyle(color: AppColors.textDark, fontWeight: FontWeight.bold)),
                          trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.textGrey),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const SavedPostsScreen()),
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    
                    // Removed Internal Updates Section (Moved to Notification Button)

                    const Text(
                      'Your Content', 
                      style: TextStyle(color: AppColors.textDark, fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    
                    // Connected Grid of Recent Content
                    // Connected Grid of Recent Content
                    Consumer(
                      builder: (context, ref, child) {
                        final allPostsAsync = ref.watch(allPostsProvider);
                        
                        return allPostsAsync.when(
                          loading: () => const Center(child: CircularProgressIndicator()),
                          error: (e, _) => const SizedBox(), // Hide on error
                          data: (allPosts) {
                            // Filter for current user's posts
                            final myPosts = user != null 
                                ? allPosts.where((p) => p.userId == user.id).toList() // Fixed: Filter by userId
                                : <PostModel>[];
                                
                            if (myPosts.isEmpty) {
                              return const Center(child: Text('No content yet. Create a post!', style: TextStyle(color: AppColors.textGrey)));
                            }

                            return GridView.builder(
                              physics: const NeverScrollableScrollPhysics(),
                              shrinkWrap: true,
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                childAspectRatio: 0.8,
                              ),
                              itemCount: myPosts.length,
                              itemBuilder: (context, index) {
                                final post = myPosts[index];
                                return Stack(
                                  children: [
                                    Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(16),
                                        // Background image or placeholder
                color: (post.mediaUrl != null && post.mediaUrl!.isNotEmpty && post.mediaType == 'image')
                    ? AppColors.deepBackground 
                    : Colors.grey.shade800,
                gradient: (post.mediaUrl == null || post.mediaUrl!.isEmpty || post.mediaType != 'image')
                    ? LinearGradient(
                        colors: [AppColors.deepBackground, AppColors.primary.withValues(alpha: 0.2)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
                image: (post.mediaUrl != null && post.mediaUrl!.isNotEmpty && post.mediaType == 'image')
                    ? DecorationImage(
                        image: NetworkImage(post.mediaUrl!),
                        fit: BoxFit.cover,
                        onError: (e, s) {
                                                  // Should be handled by using an Image widget instead of DecorationImage for better control,
                                                  // but this is a quick fix. logic below handles visuals.
                                              }
                      )
                    : null,
                                      ),
                                      alignment: Alignment.center,
                                      child: (post.mediaUrl != null && post.mediaType == 'image')
                                          ? null // Image is setting background
                                          : (post.mediaUrl != null && post.mediaType == 'video')
                                              ? GestureDetector(
                                                  onTap: () {
                                                    Navigator.push(
                                                      context,
                                                      MaterialPageRoute(builder: (context) => FullScreenVideoPlayer(videoUrl: post.mediaUrl!)),
                                                    );
                                                  },
                                                  child: const Center(child: Icon(Icons.play_circle_fill, size: 64, color: Colors.white70)),
                                                )
                                              : const Icon(Icons.article, color: Colors.white24, size: 48), // Fallback icon
                                    ),
                                    
                                    // Gradient Overlay for Text Readability
                                    Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(16),
                                        gradient: const LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            Colors.transparent, 
                                            Colors.black87
                                          ],
                                          stops: [0.5, 1.0],
                                        ),
                                      ),
                                      padding: const EdgeInsets.all(12),
                                      alignment: Alignment.bottomLeft,
                                      child: Text(
                                        (post.contentText != null && post.contentText!.isNotEmpty) 
                                            ? post.contentText! 
                                            : 'No Caption',
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13), 
                                      ),
                                    ),

                                    // Delete Option
                                    Positioned(
                                      top: 4,
                                      right: 4,
                                      child: PopupMenuButton(
                                        icon: const Icon(Icons.more_vert, color: Colors.white70, size: 20),
                                        padding: EdgeInsets.zero,
                                        itemBuilder: (context) => [
                                          const PopupMenuItem(
                                            value: 'delete',
                                            child: Row(
                                              children: [
                                                Icon(Icons.delete, color: AppColors.error, size: 20),
                                                SizedBox(width: 8),
                                                Text('Delete', style: TextStyle(color: AppColors.error)),
                                              ],
                                            ),
                                          ),
                                        ],
                                        onSelected: (value) async {
                                          if (value == 'delete') {
                                             final confirm = await showDialog<bool>(
                                              context: context,
                                              builder: (context) => AlertDialog(
                                                backgroundColor: AppColors.deepBackground,
                                                title: const Text('Delete Post', style: TextStyle(color: AppColors.textDark)),
                                                content: const Text('Are you sure you want to delete this post?', style: TextStyle(color: AppColors.textGrey)),
                                                actions: [
                                                  TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                                                  TextButton(
                                                    onPressed: () => Navigator.pop(context, true),
                                                    child: const Text('Delete', style: TextStyle(color: AppColors.error)),
                                                  ),
                                                ],
                                              ),
                                            );

                                            if (confirm == true) {
                                              try {
                                                await ref.read(postRepositoryProvider).deletePost(post.id);
                                                if (context.mounted) {
                                                   ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Post deleted')));
                                                }
                                              } catch (e) {
                                                if (context.mounted) {
                                                   ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to delete: $e')));
                                                }
                                              }
                                            }
                                          }
                                        },
                                      ),
                                    ),
                                  ],
                                );
                              },
                            );
                          }
                        );
                      }
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _DashboardActionCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: AppColors.deepBackground, // Dark background for the button itself
          boxShadow: [
            // 3D Shadow Effect (Neumorphic-ish pop)
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              offset: const Offset(4, 4),
              blurRadius: 8,
            ),
            BoxShadow(
              color: AppColors.lightBackground.withValues(alpha: 0.1), // Highlight
              offset: const Offset(-2, -2),
              blurRadius: 4,
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(label, style: const TextStyle(color: AppColors.textDark, fontWeight: FontWeight.bold, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}

class _LeaderTimelineDelegate extends SliverPersistentHeaderDelegate {
  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      height: 60,
      color: AppColors.deepBackground.withValues(alpha: 0.95), // Deep background
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: const Text(
        'Dashboard',
        style: TextStyle(
          color: AppColors.textDark, // White text
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  @override
  double get maxExtent => 60;

  @override
  double get minExtent => 60;

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) => false;
}
