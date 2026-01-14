import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import 'tabs/explore_tab.dart';
import '../../../core/theme/app_gradients.dart';
import '../../auth/auth_repository.dart';
import '../../../shared/widgets/glass_container.dart';

class WorshiperHomeScreen extends ConsumerWidget {
  const WorshiperHomeScreen({super.key});

  void _showProfileInfo(BuildContext context, dynamic user) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Profile',
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, anim1, anim2) {
        return Center(
          child: Material(
            color: Colors.transparent,
            child: FadeTransition(
              opacity: anim1,
              child: ScaleTransition(
                scale: CurvedAnimation(parent: anim1, curve: Curves.easeOutBack),
                child: SizedBox(
                  width: 280,
                  child: GlassContainer(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircleAvatar(
                          radius: 40,
                          backgroundColor: AppColors.primary.withOpacity(0.1),
                          backgroundImage: user.avatarUrl != null ? NetworkImage(user.avatarUrl!) : null,
                          child: user.avatarUrl == null ? const Icon(Icons.person, size: 40, color: AppColors.primary) : null,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Account Active',
                          style: TextStyle(color: AppColors.accent, fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          user.name,
                          style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          user.email ?? '',
                          style: const TextStyle(color: Colors.white70, fontSize: 14),
                        ),
                        const SizedBox(height: 24),
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Great', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [

          // Fixed Background with Gradient (Worshiper Theme)
          Container(
            decoration: const BoxDecoration(
              gradient: AppGradients.worshiperBackground,
            ),
          ),
          
          // Content with Top/Bottom Scroll Fade
          ShaderMask(
            shaderCallback: (Rect bounds) {
              return const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.white, Colors.white, Colors.transparent],
                stops: [0.0, 0.02, 0.98, 1.0],
              ).createShader(bounds);
            },
            blendMode: BlendMode.dstIn,
            child: const ExploreTab(),
          ),
          
          // Custom Header
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    // Logo
                    const Text(
                      'FaithConnect',
                      style: TextStyle(
                        color: AppColors.primary, // Sky Blue
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const Spacer(),
                    
                    // Notification Icon
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primary.withOpacity(0.1),
                      ),
                      child: IconButton(
                        onPressed: () {}, 
                        icon: const Icon(Icons.notifications_none, color: AppColors.primary, size: 20),
                        tooltip: 'Notifications',
                      ),
                    ),
                    const SizedBox(width: 12),
                    
                    // Profile Indicator
                    GestureDetector(
                      onTap: () {
                        final user = userAsync.value;
                        if (user != null) {
                          _showProfileInfo(context, user);
                        }
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.primary.withOpacity(0.5), width: 1.5),
                        ),
                        child: CircleAvatar(
                          radius: 18,
                          backgroundColor: AppColors.primary.withOpacity(0.1),
                          backgroundImage: userAsync.when(
                            data: (user) => user?.avatarUrl != null ? NetworkImage(user!.avatarUrl!) : null,
                            loading: () => null,
                            error: (_, __) => null,
                          ),
                          child: userAsync.when(
                            data: (user) => user?.avatarUrl == null ? const Icon(Icons.person, color: AppColors.primary, size: 20) : null,
                            loading: () => const SizedBox(width: 10, height: 10, child: CircularProgressIndicator(strokeWidth: 2)),
                            error: (_, __) => const Icon(Icons.error, size: 16),
                          ),
                        ),
                      ),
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
