class PostModel {
  final String id;
  final String userId; // Added for filtering
  final String userName;
  final String userAvatarUrl;
  final String timeAgo;
  final String? contentText;
  // URL to media (image or video)
  final String? mediaUrl;
  // Type of media: "image" or "video"
  final String? mediaType;
  final int likesCount;
  final int commentsCount;
  final bool isLiked;

  const PostModel({
    required this.id,
    required this.userId,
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
}
