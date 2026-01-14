import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/assets.dart'; // Assuming we have assets

class ReelData {
  final String id;
  final String videoUrl;
  final String caption;
  final String userName;
  final String userAvatarUrl;
  final int likes;
  final int comments;
  final String musicTrack;
  final bool isLiked;

  ReelData({
    required this.id,
    required this.videoUrl,
    required this.caption,
    required this.userName,
    required this.userAvatarUrl,
    this.likes = 0,
    this.comments = 0,
    required this.musicTrack,
    this.isLiked = false,
  });
}

final reelsProvider = Provider<List<ReelData>>((ref) {
  return [
    ReelData(
      id: '1',
      videoUrl: 'https://storage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4',
      caption: 'Finding peace in the chaos. 🙏 #Faith #Peace',
      userName: 'GracefulLiving',
      userAvatarUrl: Assets.defaultAvatar,
      likes: 1240,
      comments: 45,
      musicTrack: 'Original Audio - GracefulLiving',
      isLiked: true,
    ),
    ReelData(
      id: '2',
      videoUrl: 'https://storage.googleapis.com/gtv-videos-bucket/sample/ElephantsDream.mp4',
      caption: 'Sunday service highlights! What a blessed day.',
      userName: 'CityChurch',
      userAvatarUrl: Assets.defaultAvatar,
      likes: 890,
      comments: 22,
      musicTrack: 'Worship Flow - CityWorship',
      isLiked: false,
    ),
    ReelData(
      id: '3',
      videoUrl: 'https://storage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
      caption: 'Remember to smile today! God loves you.',
      userName: 'PastorMike',
      userAvatarUrl: Assets.defaultAvatar,
      likes: 3500,
      comments: 120,
      musicTrack: 'Joyful Noise - GospelChoir',
      isLiked: false,
    ),
  ];
});
