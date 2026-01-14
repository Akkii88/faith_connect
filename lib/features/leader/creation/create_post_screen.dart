import 'package:flutter/foundation.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_gradients.dart';
import '../../../../shared/widgets/glass_container.dart';
import '../../../../core/models/post_model.dart'; // Import PostModel
import '../../../../core/constants/assets.dart'; // Import Assets
import '../../worshiper/home/providers/posts_provider.dart'; // Import Provider
import '../../auth/auth_repository.dart'; // Import Auth
import '../../shared/data/post_repository.dart'; // Import PostRepo (Supabase)

class CreatePostScreen extends ConsumerStatefulWidget {
  const CreatePostScreen({super.key});

  @override
  ConsumerState<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends ConsumerState<CreatePostScreen> {
  final TextEditingController _captionController = TextEditingController();
  XFile? _selectedMedia;
  String? _selectedMediaType; // "image" or "video"
  bool _isPosting = false;

  @override
  void dispose() {
    _captionController.dispose();
    super.dispose();
  }

  Future<void> _pickMedia(ImageSource source, {bool isVideo = false}) async {
    final picker = ImagePicker();
    XFile? file;
    if (isVideo) {
      file = await picker.pickVideo(source: source);
    } else {
      file = await picker.pickImage(source: source);
    }
    
    if (file != null) {
      setState(() {
        _selectedMedia = file;
        _selectedMediaType = isVideo ? 'video' : 'image';
      });
    }
  }

  bool _isVideo(String path) {
    final p = path.toLowerCase();
    return p.endsWith('mp4') || p.endsWith('mov') || p.endsWith('avi') || p.endsWith('webm'); 
  }

  void _showMediaOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => GlassContainer(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Select Media Type', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _MediaOption(
                  icon: Icons.image, 
                  label: 'Photo', 
                  onTap: () {
                    Navigator.pop(context);
                    _pickMedia(ImageSource.gallery, isVideo: false);
                  },
                ),
                _MediaOption(
                  icon: Icons.videocam, 
                  label: 'Video', 
                  onTap: () {
                    Navigator.pop(context);
                    _pickMedia(ImageSource.gallery, isVideo: true);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _handlePost() async {
    if (_captionController.text.isEmpty && _selectedMedia == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add some content to your post.')),
      );
      return;
    }

    setState(() => _isPosting = true);

    try {
      // Get Current User
      final user = ref.read(authRepositoryProvider).currentUser;
      if (user == null) {
        throw Exception('User not logged in');
      }

      // Determine media type based on file extension
      String? mediaType;
      File? mediaFile;
      if (_selectedMedia != null) {
        if (!kIsWeb) {
           mediaFile = File(_selectedMedia!.path);
        }
      }

      // Determine Media Type
      // We now determine this at pick time
      mediaType = _selectedMediaType; 

      // Fallback check if for some reason it's null (shouldn't be)
      if (mediaType == null && _selectedMedia != null) {
         final path = _selectedMedia!.path.toLowerCase();
         if (path.endsWith('mp4') || path.endsWith('mov') || path.endsWith('avi') || path.endsWith('webm')) {
           mediaType = 'video';
         } else {
           mediaType = 'image';
         }
      }

      // Create Post in Supabase (Real Data)
      await ref.read(postRepositoryProvider).createPost(
        userId: user.id,
        userName: user.userMetadata?['display_name'] ?? 'Faith Leader',
        userAvatar: Assets.defaultAvatar, // Or fetch real avatar
        contentText: _captionController.text,
        mediaFile: mediaFile,
        mediaBytes: _selectedMedia != null ? await _selectedMedia!.readAsBytes() : null,
        mediaType: mediaType,
      );

      if (mounted) {
        setState(() => _isPosting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Post created successfully!'),
            backgroundColor: AppColors.secondary,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isPosting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error creating post: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('New Post', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          TextButton(
            onPressed: _isPosting ? null : _handlePost,
            child: _isPosting 
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.accent))
              : const Text('Post', style: TextStyle(color: AppColors.accent, fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: Stack(
        children: [
          // Background (Leader Theme)
          Container(
            decoration: const BoxDecoration(
              gradient: AppGradients.leaderBackground,
            ),
          ),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Image Picker Area
                    GestureDetector(
                      onTap: _showMediaOptions,
                      child: GlassContainer(
                        padding: EdgeInsets.zero,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxHeight: 400),
                          child: _selectedMedia != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(16),
                                  child: _selectedMediaType == 'video'
                                      ? Container(
                                          color: Colors.black87,
                                          child: const Center(
                                            child: Icon(Icons.play_circle_fill, size: 64, color: Colors.white70),
                                          ),
                                        )
                                      : (kIsWeb
                                          ? Image.network(_selectedMedia!.path, fit: BoxFit.contain)
                                          : Image.file(File(_selectedMedia!.path), fit: BoxFit.contain)),
                                )
                              : Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: const [
                                    Icon(Icons.add_a_photo, size: 64, color: Colors.white54),
                                    SizedBox(height: 16),
                                    Text(
                                      'Add Photo/Video',
                                      style: TextStyle(color: Colors.white54, fontSize: 18),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ),
                  
                  const SizedBox(height: 24),

                  // Caption Field
                  GlassContainer(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: TextField(
                      controller: _captionController,
                      maxLines: 5,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        hintText: 'Share your message of faith...',
                        hintStyle: TextStyle(color: Colors.white38),
                        border: InputBorder.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Options Row (Tags, Location - Visual only for now)
                  Row(
                    children: [
                      _OptionChip(icon: FontAwesomeIcons.hashtag, label: 'Tags'),
                      const SizedBox(width: 12),
                      _OptionChip(icon: FontAwesomeIcons.locationDot, label: 'Location'),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MediaOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _MediaOption({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 30, 
            backgroundColor: Colors.white24,
            child: Icon(icon, color: Colors.white, size: 30),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(color: Colors.white)),
        ],
      ),
    );
  }
}

class _OptionChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _OptionChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white70),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 13)),
        ],
      ),
    );
  }
}
