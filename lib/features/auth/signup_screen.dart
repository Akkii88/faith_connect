import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../core/theme/app_colors.dart';
import '../../core/constants/assets.dart';
import '../../shared/widgets/glass_container.dart';
import '../../shared/widgets/glass_text_field.dart';
import '../../shared/widgets/gradient_button.dart';
import '../../shared/data/user_model.dart';
import 'auth_repository.dart';
import 'login_screen.dart';

class SignupScreen extends ConsumerStatefulWidget {
  final UserRole? initialRole;
  const SignupScreen({super.key, this.initialRole});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  
  late UserRole _selectedRole;
  String _selectedFaith = 'Christianity';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _selectedRole = widget.initialRole ?? UserRole.worshiper;
  }

  final List<String> _faiths = [
    'Christianity',
    'Islam',
    'Hinduism',
    'Buddhism',
    'Sikhism',
    'Judaism',
    'Other',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signUp() async {
    if (_nameController.text.isEmpty || 
        _emailController.text.isEmpty || 
        _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      await ref.read(authRepositoryProvider).signUp(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
        name: _nameController.text.trim(),
        role: _selectedRole.name,
        faith: _selectedFaith,
        profileImage: _imageFile,
      );
      if (mounted) {
        
        Navigator.popUntil(context, (route) => route.isFirst);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception: ', '')),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  File? _imageFile;

  Future<void> _pickImage() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        setState(() => _imageFile = File(pickedFile.path));
      }
    } catch (e) {
       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error picking image: $e')));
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
            top: -100,
            left: -100,
            child: Container(
              width: 350,
              height: 350,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accent.withOpacity(0.15),
                    blurRadius: 100,
                    spreadRadius: 50,
                  ),
                ],
              ),
            ).animate(onPlay: (controller) => controller.repeat(reverse: true))
              .scale(duration: 5.seconds, begin: const Offset(1, 1), end: const Offset(1.2, 1.2)),
          ),

          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: GlassContainer(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                borderRadius: 24,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Join as ${_selectedRole == UserRole.leader ? 'Leader' : 'Worshiper'}',
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.white, // Dark text
                      ),
                    ).animate().slideY(begin: 0.2, duration: 400.ms).fade(),
                    
                    const SizedBox(height: 32),
                    
                    // Profile Photo Picker
                    GestureDetector(
                      onTap: _pickImage,
                      child: Stack(
                        children: [
                          Container(
                            width: 110,
                            height: 110,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.1),
                              shape: BoxShape.circle,
                              image: _imageFile != null 
                                  ? DecorationImage(image: FileImage(_imageFile!), fit: BoxFit.cover)
                                  : null,
                              border: Border.all(color: AppColors.primary.withOpacity(0.5), width: 2),
                              boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, spreadRadius: 2)],
                            ),
                            child: _imageFile == null 
                                ? const Icon(Icons.person, size: 50, color: Colors.white38)
                                : null,
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.camera_alt, color: Colors.white, size: 16),
                            ),
                          ),
                        ],
                      ),
                    ).animate().scale(delay: 200.ms).fade(),
                    
                    const SizedBox(height: 32),
                    
                    // Fields
                    GlassTextField(
                      hintText: 'Full Name',
                      controller: _nameController,
                      prefixIcon: const Icon(Icons.person_outline, color: AppColors.textGrey),
                    ).animate().slideX(begin: 0.1, delay: 300.ms).fade(),
                    
                    const SizedBox(height: 16),
                    
                    GlassTextField(
                      hintText: 'Email',
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      prefixIcon: const Icon(Icons.email_outlined, color: AppColors.textGrey),
                    ).animate().slideX(begin: 0.1, delay: 400.ms).fade(),
                    
                    const SizedBox(height: 16),
                    
                    GlassTextField(
                      hintText: 'Password',
                      controller: _passwordController,
                      obscureText: true,
                      prefixIcon: const Icon(Icons.lock_outline, color: AppColors.textGrey),
                    ).animate().slideX(begin: 0.1, delay: 500.ms).fade(),
                    
                    const SizedBox(height: 16),
                    
                    // Faith Dropdown in Glass style
                    GlassContainer(
                      opacity: 0.1,
                      blur: 20,
                      borderRadius: 16,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedFaith,
                          dropdownColor: AppColors.lightBackground, 
                          icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.textGrey),
                          isExpanded: true,
                          style: const TextStyle(color: Colors.white, fontSize: 16), 
                          items: _faiths.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                          onChanged: (val) {
                            if (val != null) setState(() => _selectedFaith = val);
                          },
                        ),
                      ),
                    ).animate().slideX(begin: 0.1, delay: 600.ms).fade(),
                    
                    const SizedBox(height: 40),
                    
                    GradientButton(
                      text: 'Sign Up',
                      onTap: _signUp,
                      isLoading: _isLoading,
                    ).animate().slideY(begin: 0.2, delay: 700.ms).fade(),
                    
                     const SizedBox(height: 16),
                     
                     Align(
                       alignment: Alignment.center,
                       child: TextButton(
                        onPressed: () {
                          Navigator.pushReplacement( // Use pushReplacement to switch to Login
                            context,
                            MaterialPageRoute(
                              builder: (context) => LoginScreen(role: _selectedRole.name),
                            ),
                          );
                        },
                        child: RichText(
                        text: const TextSpan(
                          text: "Already have an account? ",
                          style: TextStyle(color: AppColors.textLight),
                          children: [
                            TextSpan(
                              text: "Login",
                              style: TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                                           ),
                     ).animate().fade(delay: 800.ms),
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
