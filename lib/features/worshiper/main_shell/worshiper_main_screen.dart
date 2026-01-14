import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/glass_container.dart';
import '../home/worshiper_home_screen.dart';
import '../leaders/leaders_screen.dart';
import '../reels/reels_screen.dart';
import '../profile/profile_screen.dart';

class WorshiperMainScreen extends ConsumerStatefulWidget {
  const WorshiperMainScreen({super.key});

  @override
  ConsumerState<WorshiperMainScreen> createState() => _WorshiperMainScreenState();
}

class _WorshiperMainScreenState extends ConsumerState<WorshiperMainScreen> {
  int _currentIndex = 0;
  bool _showNav = true;
  bool _hasShownWelcome = false;
  Timer? _hideNavTimer;

  final List<String> _spiritualMessages = [
    "Faith is taking the first step even when you don't see the whole staircase.",
    "Do not lose hope, nor be sad.",
    "The Lord is my shepherd; I shall not want.",
    "Peace comes from within. Do not seek it without.",
    "Trust in God's timing. It's better to wait a while and have things fall into place than to rush and have things fall apart.",
  ];

  @override
  void initState() {
    super.initState();
    if (!_hasShownWelcome) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showSpiritualWelcome();
      });
    }
  }

  @override
  void dispose() {
    _hideNavTimer?.cancel();
    super.dispose();
  }

  void _startHideTimer() {
    _hideNavTimer?.cancel();
    _hideNavTimer = Timer(const Duration(seconds: 2), () {
      if (mounted && _currentIndex == 2) {
        setState(() => _showNav = false);
      }
    });
  }

  void _showSpiritualWelcome() {
    setState(() {
      _hasShownWelcome = true;
    });

    final message = (_spiritualMessages..shuffle()).first;

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Welcome',
      transitionDuration: const Duration(milliseconds: 600),
      pageBuilder: (context, anim1, anim2) {
        return Center(
          child: Material(
            color: Colors.transparent,
            child: ScaleTransition(
              scale: CurvedAnimation(parent: anim1, curve: Curves.elasticOut),
              child: Container(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.8, // Limit width
                  maxHeight: 400, // Limit height
                ),
                margin: const EdgeInsets.symmetric(horizontal: 40),
                child: GlassContainer(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min, // Important for wrapping content
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(FontAwesomeIcons.dove, color: Colors.white, size: 32),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Welcome Back',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        '"$message"',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 16,
                          fontStyle: FontStyle.italic,
                          color: Colors.white70,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.accent,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Blessings', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  final List<Widget> _screens = [
    const WorshiperHomeScreen(),
    const LeadersScreen(),
    const ReelsScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true, // Important for glass effect over content
      body: Stack(
        children: [
          _screens[_currentIndex],
          // Hover/Touch Zone to show Nav in Reels mode
          if (_currentIndex == 2)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 100, // Increased height for easier hover
              child: MouseRegion( // For desktop/web "hover"
                onEnter: (_) {
                  _hideNavTimer?.cancel();
                  setState(() => _showNav = true);
                },
                onExit: (_) {
                   _startHideTimer();
                },
                child: GestureDetector( // For mobile touch (tap to toggle/show)
                  onTap: () {
                    setState(() => _showNav = !_showNav);
                    if (_showNav) _startHideTimer();
                  },
                  behavior: HitTestBehavior.translucent,
                  child: Container(color: Colors.transparent),
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: AnimatedSlide(
        duration: const Duration(milliseconds: 500), // Slower animation as requested (little delay/smooth)
        curve: Curves.easeInOut,
        offset: (_currentIndex == 2 && !_showNav) ? const Offset(0, 2.0) : Offset.zero,
        child: Container(
          padding: const EdgeInsets.only(bottom: 20, left: 20, right: 20, top: 0),
          color: Colors.transparent,
          child: GlassContainer(
            borderRadius: 30,
            padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildNavItem(0, FontAwesomeIcons.house, 'Home'),
                _buildNavItem(1, FontAwesomeIcons.users, 'Connect'),
                _buildNavItem(2, FontAwesomeIcons.play, 'Reels'),
                _buildNavItem(3, FontAwesomeIcons.user, 'Profile'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final isSelected = _currentIndex == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _currentIndex = index;
          if (_currentIndex == 2) {
             _showNav = true; // Show initially
             _startHideTimer(); // Then hide after delay
          } else {
            _showNav = true; // Always show for other tabs
            _hideNavTimer?.cancel();
          }
        });
      },
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: isSelected ? AppColors.accent : Colors.white70,
            size: 20,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: isSelected ? AppColors.accent : Colors.white70,
              fontSize: 10,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
