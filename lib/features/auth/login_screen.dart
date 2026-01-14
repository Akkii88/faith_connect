import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart'; // Added for consistent icons if needed
import '../../core/theme/app_colors.dart';
import '../../shared/widgets/glass_container.dart';
import '../../shared/widgets/glass_text_field.dart';
import '../../shared/widgets/gradient_button.dart';
import 'auth_repository.dart';
import 'signup_screen.dart';
import '../../shared/data/user_model.dart'; // Ensure UserRole is available

class LoginScreen extends ConsumerStatefulWidget {
  final String? role;
  const LoginScreen({super.key, this.role});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  Future<void> _login() async {
    setState(() => _isLoading = true);
    try {
      await ref.read(authRepositoryProvider).signIn(
            _emailController.text.trim(),
            _passwordController.text.trim(),
          );
      if (mounted) {
        
        // Validation success, navigation is handled by AuthWrapper
        Navigator.popUntil(context, (route) => route.isFirst);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Login failed: ${e.toString().replaceAll("Exception:", "")}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        leading: BackButton(color: Colors.white, onPressed: () => Navigator.pop(context)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Stack(
        children: [
          // Background
           Positioned.fill(
            child: Container(
              color: AppColors.deepBackground,
            ),
          ),
           Positioned(
            bottom: -100,
            left: -50,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.15),
                    blurRadius: 100,
                    spreadRadius: 50,
                  ),
                ],
              ),
            ).animate(onPlay: (controller) => controller.repeat(reverse: true))
              .scale(duration: 4.seconds, begin: const Offset(1, 1), end: const Offset(1.3, 1.3)),
          ),

          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: GlassContainer(
                padding: const EdgeInsets.all(32),
                borderRadius: 24,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.role == 'leader' ? 'Leader Login' : 'Welcome Back',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white, 
                      ),
                    ).animate().slideY(begin: 0.2, duration: 400.ms).fade(),
                    const SizedBox(height: 8),
                     const Text(
                      'Sign in to continue your journey',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.textLight, 
                      ),
                    ).animate().slideY(begin: 0.2, delay: 100.ms, duration: 400.ms).fade(),

                    const SizedBox(height: 32),
                    
                    GlassTextField(
                      hintText: 'Email',
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      prefixIcon: const Icon(Icons.email_outlined, color: AppColors.textGrey),
                    ).animate().slideX(begin: 0.1, delay: 200.ms).fade(),
                    
                    const SizedBox(height: 16),
                    
                    GlassTextField(
                      hintText: 'Password',
                      controller: _passwordController,
                      obscureText: true,
                      prefixIcon: const Icon(Icons.lock_outline, color: AppColors.textGrey),
                    ).animate().slideX(begin: 0.1, delay: 300.ms).fade(),
                    
                    const SizedBox(height: 32),
                    
                    GradientButton(
                      text: 'Login',
                      onTap: _login,
                      isLoading: _isLoading,
                    ).animate().slideY(begin: 0.2, delay: 400.ms).fade(),
                    
                    const SizedBox(height: 24),
                    
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => SignupScreen(
                              initialRole: widget.role == 'leader' ? UserRole.leader : UserRole.worshiper
                            ),
                          ),
                        );
                      },
                      child: RichText(
                        text: const TextSpan(
                          text: "Don't have an account? ",
                          style: TextStyle(color: AppColors.textLight),
                          children: [
                            TextSpan(
                              text: "Sign Up",
                              style: TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ).animate().fade(delay: 600.ms),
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
