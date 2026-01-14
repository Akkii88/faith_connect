import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/auth_repository.dart';
import '../../features/auth/intro_screen.dart';
import '../../features/leader/dashboard/leader_dashboard_screen.dart';
import '../../features/leader/dashboard/leader_dashboard_screen.dart';
import '../../features/worshiper/main_shell/worshiper_main_screen.dart';
import '../../shared/data/user_model.dart';
import '../../core/theme/app_colors.dart';

class AuthWrapper extends ConsumerWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    
    return authState.when(
      data: (user) {
        if (user == null) {
          debugPrint('AuthWrapper: No user logged in');
          return const IntroScreen();
        }
        
        debugPrint('AuthWrapper: User logged in: ${user.id}');
        // Fetch full user data to check role
        final userProfileAsync = ref.watch(currentUserProvider);
        
        return userProfileAsync.when(
          data: (userProfile) {
            if (userProfile == null) {
              debugPrint('AuthWrapper: User profile is NULL for id: ${user.id}');
              // If profile is missing, we shouldn't just spin. 
              // For now, let's show an error and a logout button to reset state.
              return Scaffold(
                body: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('User profile not found in database.', style: TextStyle(color: AppColors.textDark)),
                      const SizedBox(height: 16),
                      TextButton(
                        onPressed: () => ref.read(authRepositoryProvider).signOut(),
                        child: const Text('Logout', style: TextStyle(color: AppColors.primary)),
                      ),
                      TextButton(
                        onPressed: () async {
                          try {
                            await ref.read(authRepositoryProvider).deleteAccount();
                          } catch (e) {
                            debugPrint('Delete account failed: $e');
                          }
                        },
                        child: const Text('Delete Account & Reuse Email', style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                ),
              );
            }
            
            debugPrint('AuthWrapper: User profile found. Role: ${userProfile.role}');
            if (userProfile.role == UserRole.leader) {
              return const LeaderDashboardScreen();
            } else {
              return const WorshiperMainScreen();
            }
          },
          loading: () {
            debugPrint('AuthWrapper: Loading user profile...');
            return const Scaffold(body: Center(child: CircularProgressIndicator(color: AppColors.primary))); // Blue spinner
          },
          error: (e, st) {
            debugPrint('AuthWrapper: Error loading profile: $e');
            return Scaffold(body: Center(child: Text('Error: $e')));
          },
        );
      },
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, st) => Scaffold(body: Center(child: Text('Auth Error: $e'))),
    );
  }
}
