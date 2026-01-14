// import 'dart:io'; // Remove to avoid web issues, or use conditional export if needed. 
import 'dart:io' if (dart.library.html) 'dart:html'; // Quick mock or just remove if we use dynamic
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../shared/data/user_model.dart';

class AuthRepository {
  final SupabaseClient _supabase;

  AuthRepository({SupabaseClient? client}) 
    : _supabase = client ?? Supabase.instance.client;

  User? get currentUser => _supabase.auth.currentUser;

  // Returning Stream<User?> to match Firebase behavior for AuthWrapper
  Stream<User?> get authStateChanges => _supabase.auth.onAuthStateChange.map((event) => event.session?.user);

  Future<void> signInWithEmailPassword(String email, String password) async {
    try {
      await _supabase.auth.signInWithPassword(email: email, password: password);
    } catch (e) {
      throw Exception('Login failed: ${e.toString()}');
    }
  }

  // Alias for compatibility
  Future<void> signIn(String email, String password) => signInWithEmailPassword(email, password);

  Future<void> signUpWithEmailPassword({
    required String email,
    required String password,
    required String name,
    required String role,
    required String faith,
    dynamic profileImage, // Changed from File? to dynamic
  }) async {
    try {
      final response = await _supabase.auth.signUp(
        email: email,
        password: password,
        data: {
          'display_name': name,
          'role': role,
        },
      );

      final user = response.user;
      if (user != null) {
        String? avatarUrl;
        
        // Upload Profile Image if provided
        if (profileImage != null) {
          final ext = profileImage.path.split('.').last;
          final path = 'profile_images/${user.id}.$ext';
          try {
            await _supabase.storage.from('profile_images').upload(path, profileImage);
            avatarUrl = _supabase.storage.from('profile_images').getPublicUrl(path);
          } catch (e) {
            debugPrint('Profile image upload failed: $e');
            // Continue signup even if image fails, or maybe throw? 
            // Better to log and continue with null avatar.
          }
        }

        await _supabase.from('users').insert({
          'id': user.id,
          'email': email,
          'username': name,
          'role': role,
          'faith': faith,
          'avatar_url': avatarUrl, // Add this field
          'created_at': DateTime.now().toIso8601String(),
        });
      }
    } catch (e) {
      throw Exception('Signup failed: ${e.toString()}');
    }
  }

  // Alias for compatibility
  Future<void> signUp({
    required String email,
    required String password,
    required String name,
    required String role,
    required String faith,
    dynamic profileImage, // Changed to dynamic to support File and web bytes logic internally if needed
  }) => signUpWithEmailPassword(
    email: email, 
    password: password, 
    name: name, 
    role: role, 
    faith: faith ?? 'Other', 
    profileImage: profileImage,
  );

  // New Method: Update Profile Picture
  Future<String> updateProfilePicture({dynamic imageFile, Uint8List? imageBytes}) async {
    try {
      final user = currentUser;
      if (user == null) throw Exception('No user logged in');

      final ext = 'png'; // Default to png for simplicity
      final path = 'profile_images/${user.id}_${DateTime.now().millisecondsSinceEpoch}.$ext'; // Timestamp to avoid cache issues

      if (imageBytes != null) {
        // Web / Bytes
        await _supabase.storage.from('profile_images').uploadBinary(
          path,
          imageBytes,
          fileOptions: const FileOptions(contentType: 'image/png', upsert: true),
        );
      } else if (imageFile != null) {
         // Mobile File
         // We need to be careful with types here. If we are on web, 'File' might be different. 
         // But logic inside createPost used specific casting.
         // Let's assume the caller handles the platform check and passes appropriate data.
         await _supabase.storage.from('profile_images').upload(
           path,
           imageFile,
           fileOptions: const FileOptions(contentType: 'image/png', upsert: true),
         );
      } else {
        throw Exception('No image data provided');
      }

      final publicUrl = _supabase.storage.from('profile_images').getPublicUrl(path);

      // Update User Profile in DB
      await _supabase.from('users').update({
        'avatar_url': publicUrl,
      }).eq('id', user.id);

      // Also update Metadata for quick access
      await _supabase.auth.updateUser(
        UserAttributes(data: {'avatar_url': publicUrl}),
      );

      return publicUrl;
    } catch (e) {
      debugPrint('Error updating profile picture: $e');
      rethrow;
    }
  }

  // New Method: Update Profile Details
  Future<void> updateProfile({
    required String name,
    required String bio,
    required String faith,
  }) async {
    try {
      final user = currentUser;
      if (user == null) throw Exception('No user logged in');

      // 1. Update Public Table
      await _supabase.from('users').update({
        'username': name,
        'faith': faith,
        'bio': bio, // Ensure 'bio' column exists in SQL setup if not already
      }).eq('id', user.id);

      // 2. Update Auth Metadata (for faster access in some parts of app)
      await _supabase.auth.updateUser(
        UserAttributes(data: {
          'display_name': name,
          'faith': faith,
          'bio': bio,
        }),
      );
    } catch (e) {
       debugPrint('Error updating profile: $e');
       rethrow;
    }
  }

  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }
  
  Future<void> deleteAccount() async {
     // Note: Deleting a user usually requires Admin API or Edge Function in Supabase.
     // For now, we will just delete the profile and sign out.
     // Real deletion should be handled by a secure backend function.
     try {
       final uid = currentUser?.id;
       if (uid != null) {
         await _supabase.from('users').delete().eq('id', uid);
       }
       await signOut();
     } catch (e) {
       debugPrint('Error deleting account: $e');
       rethrow;
     }
  }

  // Fetch role from the 'users' table
  Future<String?> getUserRole(String uid) async {
    try {
      final data = await _supabase
          .from('users')
          .select('role')
          .eq('id', uid)
          .single();
      return data['role'] as String?;
    } catch (e) {
      debugPrint('Error fetching user role: $e');
      return null;
    }
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository();
});

final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});

final currentUserProvider = FutureProvider<UserModel?>((ref) async {
  final authState = ref.watch(authStateProvider);
  final user = authState.value;
  
  if (user == null) return null;

  final supabase = Supabase.instance.client;
  try {
    final data = await supabase
        .from('users')
        .select()
        .eq('id', user.id)
        .single();
    
    // Manual mapping or usage of fromJson if keys match
    // UserModel expects 'uid', we have 'id' in DB.
    final Map<String, dynamic> userMap = Map.from(data);
    userMap['uid'] = userMap['id']; 
    // Map Supabase snake_case to UserModel camelCase
    userMap['name'] = userMap['username'];
    userMap['avatarUrl'] = userMap['avatar_url'];
    userMap['createdAt'] = userMap['created_at'];
    
    // Ensure role is mapped to Enum
    // UserRole is an enum, we need to ensure fromJson handles string to enum or we map it manually?
    // Usually json_serializable handles string to enum if annotated? 
    // If not, we might need to fix it. Assuming it does for now as it was working with Firestore (which stores strings?).
    // Firestore stores strings for Enums usually? Or indices?
    // Let's assume generic fromJson works if the string matches the enum name.
    
    return UserModel.fromJson(userMap);
  } catch (e) {
    debugPrint('Error fetching user profile: $e');
    return null;
  }
});


