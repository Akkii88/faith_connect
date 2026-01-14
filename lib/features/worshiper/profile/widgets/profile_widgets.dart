import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/models/post_model.dart';

class ProfileHeader extends StatelessWidget {
  final String avatarUrl;
  final String name;
  final String bio;
  final VoidCallback onEditProfile;
  final VoidCallback onPickImage;

  const ProfileHeader({
    super.key,
    required this.avatarUrl,
    required this.name,
    required this.bio,
    required this.onEditProfile,
    required this.onPickImage,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.accent, width: 2),
                boxShadow: [
                  BoxShadow(color: AppColors.primary.withOpacity(0.5), blurRadius: 15, offset: const Offset(0, 4)),
                ],
              ),
              child: CircleAvatar(
                radius: 50,
                backgroundImage: NetworkImage(avatarUrl),
              ),
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: GestureDetector(
                onTap: onPickImage,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: AppColors.accent,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.camera_alt, size: 16, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          name,
          style: const TextStyle(
            color: AppColors.textDark, // Dark text
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Text(
            bio,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textGrey, // Grey text
              fontSize: 14,
            ),
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton(
          onPressed: onEditProfile,
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.primary, // Blue text
            side: const BorderSide(color: AppColors.secondary), // Light blue border
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          ),
          child: const Text('Edit Profile'),
        ),
      ],
    );
  }
}

class StatItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData? icon;
  final VoidCallback? onTap;

  const StatItem({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        children: [
          if (icon != null) ...[
            Icon(icon, color: AppColors.accent, size: 20),
            const SizedBox(height: 4),
          ],
          Text(
            value,
            style: const TextStyle(
              color: AppColors.textDark, // Dark text
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textGrey, // Grey text
              fontSize: 12,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

class ContentGrid extends StatelessWidget {
  final int itemCount;
  final String placeholderImage;
  final List<PostModel>? posts;

  const ContentGrid({
    super.key,
    this.itemCount = 0,
    required this.placeholderImage,
    this.posts,
  });

  @override
  Widget build(BuildContext context) {
    final count = posts?.length ?? itemCount;

    if (count == 0) {
       return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.bookmark_border, size: 48, color: Colors.white24),
            SizedBox(height: 16),
            Text('No saved posts yet', style: TextStyle(color: Colors.white54)),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(2),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 2,
        mainAxisSpacing: 2,
        childAspectRatio: 1,
      ),
      itemCount: count,
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemBuilder: (context, index) {
        final imageUrl = posts != null 
            ? (posts![index].mediaUrl != null && posts![index].mediaType == 'image' ? posts![index].mediaUrl! : placeholderImage)
            : (index % 2 == 0 ? placeholderImage : 'https://images.unsplash.com/photo-1507692049790-de58293a4697?auto=format&fit=crop&w=500&q=80');
            
        return Container(
          decoration: BoxDecoration(
            image: DecorationImage(
              image: NetworkImage(imageUrl),
              fit: BoxFit.cover,
            ),
          ),
        );
      },
    );
  }
}
