import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:flutter/foundation.dart';
import '../../../core/constants/assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_gradients.dart';
import '../../../shared/widgets/glass_container.dart';
import '../../auth/auth_repository.dart';
import '../home/providers/posts_provider.dart';
import 'widgets/profile_widgets.dart';
import 'widgets/profile_widgets.dart';
import '../../shared/screens/saved_posts_screen.dart';
import '../../shared/screens/edit_profile_screen.dart'; // Import Edit Profile

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  // Removed TabController


  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authRepositoryProvider).currentUser;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Profile', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            tooltip: 'Logout',
            onPressed: () => _confirmLogout(context, ref),
          ),
        ],
      ),
      body: Stack(
        children: [
          // Background Gradient
          Container(
            decoration: const BoxDecoration(
              gradient: AppGradients.worshiperBackground,
            ),
          ),
          
          SingleChildScrollView(
            padding: const EdgeInsets.only(top: 100, bottom: 20),
            child: Column(
              children: [
                 ProfileHeader(
                    avatarUrl: user?.userMetadata?['avatar_url'] as String? ?? Assets.defaultAvatar,
                    name: user?.userMetadata?['display_name'] as String? ?? 'Worshiper',
                    bio: user?.userMetadata?['bio'] as String? ?? 'Walking in faith. ✝️\nJohn 3:16', // Use bio from metadata
                    onEditProfile: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const EditProfileScreen()),
                      );
                    },
                    onPickImage: _pickImage,
                  ),
                  const SizedBox(height: 24),
                  
                  // Stats Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const StatItem(value: '124', label: 'Following'),
                      const SizedBox(width: 40),
                      StatItem(
                        value: '350', 
                        label: 'Faith Points', 
                        icon: Icons.star_rounded,
                        onTap: _showFaithPointsInfo,
                      ),
                    ],
                  ),

                  const SizedBox(height: 32),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: GlassContainer(
                       borderRadius: 16,
                       child: ListTile(
                         leading: const Icon(Icons.bookmark, color: AppColors.accent),
                         title: const Text('Saved Posts', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                         trailing: const Icon(Icons.arrow_forward_ios, color: Colors.white54, size: 16),
                         onTap: () {
                           Navigator.push(
                             context,
                              MaterialPageRoute(builder: (context) => const SavedPostsScreen()),
                           );
                         },
                       ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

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

  void _showFaithPointsInfo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.deepBackground,
         shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Colors.white24)),
        title: const Row(
          children: [
            Icon(Icons.star_rounded, color: AppColors.accent),
            SizedBox(width: 8),
            Text('Faith Points', style: TextStyle(color: Colors.white)),
          ],
        ),
        content: const Text(
          'Earn Faith Points by engaging with the community!\n\n'
          '🙏 Daily Prayer: +10 pts\n'
          '📖 Reading Scripture: +5 pts\n'
          '❤️ Liking & Sharing: +2 pts\n\n'
          'Use points to unlock premium content and badges.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it!', style: TextStyle(color: AppColors.accent)),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.deepBackground,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Colors.white24)),
        title: const Text('Logout', style: TextStyle(color: Colors.white)),
        content: const Text('Are you sure you want to log out?',
            style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel', style: TextStyle(color: Colors.white60)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Logout', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      if (context.mounted) {
          ref.read(authRepositoryProvider).signOut();
      }
    }
  }
}


