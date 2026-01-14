import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../core/theme/app_colors.dart';
import '../../features/worshiper/home/providers/posts_provider.dart';
import 'glass_container.dart';
import 'feed_video_player.dart'; // Import FeedVideoPlayer

class PostCard extends ConsumerStatefulWidget {
  final String postId;
  final String userName;
  final String userAvatarUrl;
  final String timeAgo;
  final String? contentText;
  final String? mediaUrl;
  final String? mediaType; // "image" or "video"
  final int likesCount;
  final int commentsCount;
  final bool isLiked;

  const PostCard({
    super.key,
    required this.postId,
    required this.userName,
    required this.userAvatarUrl,
    required this.timeAgo,
    this.contentText,
    this.mediaUrl,
    this.mediaType,
    this.likesCount = 0,
    this.commentsCount = 0,
    this.isLiked = false,
  });

  @override
  ConsumerState<PostCard> createState() => _PostCardState();
}

class _PostCardState extends ConsumerState<PostCard> with SingleTickerProviderStateMixin {
  late bool _isLiked;
  late int _currentLikes;
  late AnimationController _likeController;
  late Animation<double> _likeAnimation;

  @override
  void initState() {
    super.initState();
    _isLiked = widget.isLiked;
    _currentLikes = widget.likesCount;
    _likeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _likeAnimation = Tween<double>(begin: 1.0, end: 1.5).animate(
      CurvedAnimation(parent: _likeController, curve: Curves.easeOutBack),
    );
  }

  @override
  void dispose() {
    _likeController.dispose();
    super.dispose();
  }

  void _toggleLike() {
    setState(() {
      _isLiked = !_isLiked;
      _currentLikes += _isLiked ? 1 : -1;
    });
    
    if (_isLiked) {
      _likeController.reset();
      _likeController.forward().then((_) => _likeController.reverse());
    }
  }

  Future<void> _toggleSave() async {
     try {
       await ref.read(savedPostIdsProvider.notifier).toggleSave(widget.postId);
     } catch (e) {
       if (mounted) {
         ScaffoldMessenger.of(context).showSnackBar(
           SnackBar(content: Text('Failed to save: ${e.toString().contains("relation") ? "Database table missing. Run SQL." : "Error: $e"}')),
         );
       }
     }
  }

  void _showCommentsModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.75,
        decoration: BoxDecoration(
          color: AppColors.deepBackground.withValues(alpha: 0.95), // Light background
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          border: Border.all(color: Colors.white54),
        ),
        child: Column(
          children: [
            // Handle
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.black26, // Darker handle
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            // Header
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Comments (${widget.commentsCount})',
                style: const TextStyle(color: AppColors.textDark, fontWeight: FontWeight.bold, fontSize: 18),
              ),
            ),
            const Divider(color: Colors.black12),
            
            // Comment List
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: 5, // Mock comments
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const CircleAvatar(
                          radius: 16,
                          backgroundColor: Colors.black12,
                          child: Icon(Icons.person, color: Colors.white, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'User ${index + 1}',
                                style: const TextStyle(color: AppColors.textDark, fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                index % 2 == 0 ? 'Amen! 🙏' : 'This is so powerful. Thank you for sharing.',
                                style: const TextStyle(color: AppColors.textDark, fontSize: 14),
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.favorite_border, size: 16, color: Colors.black26),
                      ],
                    ),
                  );
                },
              ),
            ),
            
            // Input Area
            Container(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + 16,
                left: 16,
                right: 16,
                top: 16,
              ),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: Colors.black12)),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 18,
                    backgroundColor: Colors.black12,
                    child: Icon(Icons.person, color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: Colors.black12),
                      ),
                      child: const Text(
                        'Add a comment...',
                        style: TextStyle(color: AppColors.textGrey),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Icon(Icons.send, color: AppColors.accent),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _sharePost() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: const [
            Icon(Icons.check_circle, color: Colors.white),
            SizedBox(width: 12),
            Text('Shared to your story!'),
          ],
        ),
        backgroundColor: AppColors.secondary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _showMoreOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.deepBackground.withValues(alpha: 0.95),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          border: Border.all(color: Colors.white54),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.flag, color: AppColors.error),
              title: const Text('Report Post', style: TextStyle(color: AppColors.textDark)),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.hide_source, color: AppColors.textDark),
              title: const Text('Hide Post', style: TextStyle(color: AppColors.textDark)),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Watch saved state
    final isSaved = ref.watch(savedPostIdsProvider).contains(widget.postId);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: GlassContainer(
        padding: const EdgeInsets.all(0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Header
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundImage: NetworkImage(widget.userAvatarUrl),
                    backgroundColor: Colors.white10,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.userName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          widget.timeAgo,
                          style: const TextStyle(
                            color: AppColors.textGrey, // Grey text
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.more_horiz, color: AppColors.textGrey),
                    onPressed: _showMoreOptions,
                  ),
                ],
              ),
            ),

            // 2. Content (Image or Video)
            if (widget.mediaUrl != null && widget.mediaType == 'image')
              ConstrainedBox(
                 constraints: const BoxConstraints(maxHeight: 500), // Limit max height but allow dynamic width/ratio
                 child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    widget.mediaUrl!,
                    fit: BoxFit.contain, // Allow natural ratio within constraints
                    width: double.infinity,
                    errorBuilder: (c, e, s) => const SizedBox(height: 200, child: Center(child: Icon(Icons.broken_image))),
                  ),
                ),
              )
            else if (widget.mediaUrl != null && widget.mediaType == 'video')
              FeedVideoPlayer(videoUrl: widget.mediaUrl!),

            // 3. Content (Text)
            if (widget.contentText != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Text(
                  widget.contentText!,
                  style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.4), // Light text for dark bg
                ),
              ),

            // 4. Action Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
              child: Row(
                children: [
                  InkWell(
                    onTap: _toggleLike,
                    child: _ActionItem(
                      iconWidget: ScaleTransition(
                        scale: _likeAnimation,
                        child: Icon(
                          _isLiked ? FontAwesomeIcons.solidHeart : FontAwesomeIcons.heart,
                          color: _isLiked ? Colors.redAccent : AppColors.primary, // Blue icon
                          size: 20,
                        ),
                      ),
                      label: _currentLikes.toString(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  InkWell(
                    onTap: _showCommentsModal,
                    child: _ActionItem(
                      icon: FontAwesomeIcons.comment,
                      label: widget.commentsCount.toString(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  InkWell(
                    onTap: _sharePost,
                    child: const _ActionItem(
                      icon: FontAwesomeIcons.share,
                      label: 'Share',
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                   icon: Icon(
                     isSaved ? FontAwesomeIcons.solidBookmark : FontAwesomeIcons.bookmark,
                     color: isSaved ? AppColors.accent : AppColors.primary,
                     size: 20
                   ),
                   onPressed: _toggleSave,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionItem extends StatelessWidget {
  final IconData? icon;
  final Widget? iconWidget;
  final String label;
  final Color color;

  const _ActionItem({
    this.icon,
    this.iconWidget,
    required this.label,
    this.color = AppColors.primary, // Blue default
  }) : assert(icon != null || iconWidget != null);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08), // More subtle glass
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          iconWidget ?? Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white, // Light text
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
