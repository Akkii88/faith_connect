import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/widgets/glass_container.dart';
import '../../shared/widgets/gradient_button.dart';
import '../../shared/data/user_model.dart';
import 'login_screen.dart';
import 'signup_screen.dart';

class AuthChoiceScreen extends StatelessWidget {
  final UserRole role;

  const AuthChoiceScreen({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    final isLeader = role == UserRole.leader;
    final roleName = isLeader ? 'Religious Leader' : 'Worshiper';
    final roleIcon = isLeader ? FontAwesomeIcons.cross : FontAwesomeIcons.prayingHands;
    final primaryColor = isLeader ? AppColors.leaderPrimary : AppColors.worshiperPrimary;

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

          // Vignette Effect (Radial Graduate)
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 1.2,
                  colors: [
                    Colors.transparent,
                    Colors.black.withOpacity(0.8),
                  ],
                  stops: const [0.2, 1.0],
                ),
              ),
            ),
          ),

          // Subtle Animated Glow (Replacing the blobs)
          Positioned(
            top: -50,
            left: -50,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: primaryColor.withOpacity(0.15),
                    blurRadius: 100,
                    spreadRadius: 50,
                  ),
                ],
              ),
            ).animate(onPlay: (controller) => controller.repeat(reverse: true))
              .scale(duration: 5.seconds, begin: const Offset(1, 1), end: const Offset(1.3, 1.3)),
          ),

          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Hero Icon
                  Container(
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: primaryColor.withOpacity(0.1),
                      shape: BoxShape.circle,
                      border: Border.all(color: primaryColor.withOpacity(0.5), width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: primaryColor.withOpacity(0.3),
                          blurRadius: 40,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: Icon(
                      roleIcon,
                      size: 64,
                      color: primaryColor,
                    ),
                  ).animate().scale(duration: 600.ms, curve: Curves.easeOutBack).fade(),
                  
                  const SizedBox(height: 32),

                  Text(
                    'Continue as $roleName',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.outfit(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: -0.5,
                    ),
                  ).animate().slideY(begin: 0.3, delay: 200.ms).fade(),
                  
                  const SizedBox(height: 12),
                  
                  Container(
                    constraints: const BoxConstraints(maxWidth: 300),
                    child: Text(
                      'Join the community to deepen your faith and connect with others.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        color: AppColors.textLight,
                        height: 1.5,
                      ),
                    ),
                  ).animate().slideY(begin: 0.3, delay: 300.ms).fade(),
                  
                  const SizedBox(height: 48),

                  // Action Buttons
                  GlassContainer(
                    padding: const EdgeInsets.all(24),
                    borderRadius: 24,
                    child: Column(
                      children: [
                        GradientButton(
                          text: 'Log In',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => LoginScreen(role: role.name), // updated to match LoginScreen constructor usually taking string or enum? 
                                // Actually let's assume LoginScreen takes String role based on previous code.
                                // If LoginScreen takes a String, role.name is correct.
                              ), 
                            );
                          },
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => SignupScreen(initialRole: role),
                                ),
                              );
                            },
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Colors.white24, width: 1.5),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              foregroundColor: Colors.white,
                            ),
                            child: const Text(
                              'Create Account',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ).animate().slideY(begin: 0.2, delay: 400.ms).fade(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
