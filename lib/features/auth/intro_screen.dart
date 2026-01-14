import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../shared/data/user_model.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/widgets/glass_container.dart';
import 'auth_choice_screen.dart';

class IntroScreen extends StatelessWidget {
  const IntroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background Image with Gradient Overlay
          // Deep Midnight Background
          Positioned.fill(
            child: Container(
              color: AppColors.deepBackground,
            ),
          ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.2),
                    AppColors.deepBackground.withOpacity(0.9),
                  ],
                ),
              ),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   const Spacer(flex: 2),
                   // App Logo
                   Center(
                     child: Container(
                       padding: const EdgeInsets.all(24),
                       decoration: BoxDecoration(
                         color: AppColors.primary.withOpacity(0.1),
                         shape: BoxShape.circle,
                         border: Border.all(color: AppColors.primary.withOpacity(0.5), width: 1.5),
                         boxShadow: [
                           BoxShadow(
                             color: AppColors.primary.withOpacity(0.3),
                             blurRadius: 40,
                             spreadRadius: 2,
                           ),
                         ],
                       ),
                       child: const Icon(
                            FontAwesomeIcons.handsPraying,
                            size: 64,
                            color: AppColors.primary,
                          ),
                     ),
                   ).animate().scale(duration: 800.ms, curve: Curves.easeOutBack).fade(),
                   
                   const SizedBox(height: 40),
                   
                   // Hero Title
                   Text(
                     'FaithConnect',
                     style: GoogleFonts.outfit(
                       fontSize: 56,
                       fontWeight: FontWeight.bold,
                       color: Colors.white,
                       letterSpacing: -1.5,
                       height: 1.1,
                     ),
                   ).animate().slideY(begin: 0.3, duration: 800.ms, delay: 200.ms).fade(),
                   
                   const SizedBox(height: 12),

                   Text(
                     'Deepen your spiritual journey with a community that cares.',
                     style: GoogleFonts.outfit(
                       fontSize: 20,
                       color: AppColors.textLight,
                       fontWeight: FontWeight.w300,
                       height: 1.4,
                     ),
                   ).animate().slideY(begin: 0.3, duration: 800.ms, delay: 400.ms).fade(),
                   
                   const Spacer(flex: 3),

                   // Role Selection Card
                   GlassContainer(
                     padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                     borderRadius: 24,
                     child: Column(
                       mainAxisSize: MainAxisSize.min,
                       crossAxisAlignment: CrossAxisAlignment.stretch,
                       children: [
                         Text(
                           'Get Started',
                           textAlign: TextAlign.center,
                           style: GoogleFonts.outfit(
                             fontSize: 18,
                             color: Colors.white70,
                             fontWeight: FontWeight.w500,
                           ),
                         ),
                         const SizedBox(height: 24),
                         
                         // Worshiper Option
                         _RoleButton(
                           icon: FontAwesomeIcons.prayingHands,
                           title: 'Worshiper',
                           subtitle: 'Connect, Pray, Grow',
                           color: AppColors.worshiperPrimary,
                           onTap: () {
                             Navigator.push(
                               context,
                               MaterialPageRoute(builder: (context) => const AuthChoiceScreen(role: UserRole.worshiper)),
                             );
                           },
                         ),
                         
                         const SizedBox(height: 16),
                         
                         // Leader Option
                         _RoleButton(
                           icon: FontAwesomeIcons.cross,
                           title: 'Religious Leader',
                           subtitle: 'Guide your community',
                           color: AppColors.leaderPrimary,
                           isOutlined: true,
                           onTap: () {
                             Navigator.push(
                               context,
                               MaterialPageRoute(builder: (context) => const AuthChoiceScreen(role: UserRole.leader)),
                             );
                           },
                         ),
                       ],
                     ),
                   ).animate().slideY(begin: 0.2, duration: 800.ms, delay: 600.ms).fade(),
                   
                   const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoleButton extends StatefulWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;
  final bool isOutlined;

  const _RoleButton({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
    this.isOutlined = false,
  });

  @override
  State<_RoleButton> createState() => _RoleButtonState();
}

class _RoleButtonState extends State<_RoleButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
          decoration: BoxDecoration(
            color: widget.isOutlined 
                ? (_isHovered ? widget.color.withOpacity(0.1) : Colors.transparent) 
                : widget.color,
            borderRadius: BorderRadius.circular(20),
            border: widget.isOutlined 
                ? Border.all(
                    color: _isHovered ? widget.color : Colors.white24, 
                    width: 1.5
                  ) 
                : null,
            boxShadow: [
              BoxShadow(
                color: widget.color.withOpacity(_isHovered ? 0.6 : 0.3),
                blurRadius: _isHovered ? 30 : 16,
                spreadRadius: _isHovered ? 4 : 0,
                offset: Offset(0, _isHovered ? 0 : 8),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(widget.icon, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.subtitle,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              AnimatedSlide(
                offset: _isHovered ? const Offset(0.2, 0) : Offset.zero,
                duration: const Duration(milliseconds: 200),
                child: const Icon(Icons.arrow_forward_ios, color: Colors.white54, size: 16),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
