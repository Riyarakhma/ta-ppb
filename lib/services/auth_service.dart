import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';

class AuthService {
  final SupabaseClient _supabase = SupabaseConfig.client;

  // Get current user
  User? get currentUser => _supabase.auth.currentUser;

  // Sign Up dengan email & password
  Future<AuthResponse> signUp(String email, String password) async {
    try {
      return await _supabase.auth.signUp(
        email: email,
        password: password,
      );
    } catch (e) {
      print('Error signing up: $e');
      rethrow;
    }
  }

  // Sign In dengan email & password
  Future<AuthResponse> signIn(String email, String password) async {
    try {
      return await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
    } catch (e) {
      print('Error signing in: $e');
      rethrow;
    }
  }

  // Sign Out
  Future<void> signOut() async {
    try {
      await _supabase.auth.signOut();
    } catch (e) {
      print('Error signing out: $e');
      rethrow;
    }
  }

  // Auth State Changes Stream (untuk detect login/logout)
  Stream<AuthState> get authStateChanges => _supabase.auth.onAuthStateChange;

  // Check if user is logged in
  bool get isLoggedIn => currentUser != null;

  // Get user ID
  String? get userId => currentUser?.id;

  // Get user email
  String? get userEmail => currentUser?.email;
}

// ============================================
// FILE: lib/services/profile_service.dart
// ============================================

import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import '../models/profile_model.dart';

class ProfileService {
  final SupabaseClient _supabase = SupabaseConfig.client;

  // CREATE - Buat profile baru
  Future<ProfileModel?> createProfile(ProfileModel profile) async {
    try {
      final response = await _supabase
          .from('profiles')
          .insert(profile.toJson())
          .select()
          .single();
      
      return ProfileModel.fromJson(response);
    } catch (e) {
      print('Error creating profile: $e');
      return null;
    }
  }

  // READ - Ambil profile user by userId
  Future<ProfileModel?> getProfile(String userId) async {
    try {
      final response = await _supabase
          .from('profiles')
          .select()
          .eq('user_id', userId)
          .maybeSingle();
      
      if (response == null) return null;
      return ProfileModel.fromJson(response);
    } catch (e) {
      print('Error getting profile: $e');
      return null;
    }
  }

  // UPDATE - Update profile
  Future<bool> updateProfile(String userId, Map<String, dynamic> updates) async {
    try {
      updates['updated_at'] = DateTime.now().toIso8601String();
      
      await _supabase
          .from('profiles')
          .update(updates)
          .eq('user_id', userId);
      
      return true;
    } catch (e) {
      print('Error updating profile: $e');
      return false;
    }
  }

  // DELETE - Hapus profile
  Future<bool> deleteProfile(String userId) async {
    try {
      await _supabase
          .from('profiles')
          .delete()
          .eq('user_id', userId);
      
      return true;
    } catch (e) {
      print('Error deleting profile: $e');
      return false;
    }
  }

  // UPLOAD AVATAR - Upload foto profile ke storage
  Future<String?> uploadAvatar(String userId, Uint8List imageBytes, String fileName) async {
    try {
      final path = '$userId/$fileName';
      
      // Upload ke bucket 'avatars'
      await _supabase.storage
          .from('avatars')
          .uploadBinary(
            path,
            imageBytes,
            fileOptions: const FileOptions(
              upsert: true, // Overwrite if exists
              contentType: 'image/jpeg',
            ),
          );
      
      // Get public URL
      final publicUrl = _supabase.storage
          .from('avatars')
          .getPublicUrl(path);
      
      return publicUrl;
    } catch (e) {
      print('Error uploading avatar: $e');
      return null;
    }
  }

  // DELETE AVATAR - Hapus foto profile dari storage
  Future<bool> deleteAvatar(String userId, String fileName) async {
    try {
      final path = '$userId/$fileName';
      
      await _supabase.storage
          .from('avatars')
          .remove([path]);
      
      return true;
    } catch (e) {
      print('Error deleting avatar: $e');
      return false;
    }
  }

  // UPDATE GLOW POINTS - Tambah glow points & update level
  Future<bool> updateGlowPoints(String userId, int pointsToAdd) async {
    try {
      // Get current profile
      final profile = await getProfile(userId);
      if (profile == null) return false;

      // Calculate new points & level
      final newPoints = profile.glowPoints + pointsToAdd;
      final newLevel = (newPoints / 100).floor() + 1;

      // Update profile
      await updateProfile(userId, {
        'glow_points': newPoints,
        'glow_level': newLevel > 10 ? 10 : newLevel, // Max level 10
      });

      return true;
    } catch (e) {
      print('Error updating glow points: $e');
      return false;
    }
  }
}
