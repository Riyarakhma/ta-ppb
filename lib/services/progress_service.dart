import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../config/supabase_config.dart';
import '../models/progress_model.dart';

class ProgressService {
  final SupabaseClient _supabase = SupabaseConfig.client;

  // CREATE - Tambah progress foto baru
  Future<ProgressModel?> createProgress(ProgressModel progress) async {
    try {
      final response = await _supabase
          .from('skin_progress')
          .insert(progress.toJson())
          .select()
          .single();

      return ProgressModel.fromJson(response);
    } catch (e) {
      print('Error creating progress: $e');
      return null;
    }
  }

  // READ - Ambil semua progress user
  Future<List<ProgressModel>> getProgressList(String userId) async {
    try {
      final response = await _supabase
          .from('skin_progress')
          .select()
          .eq('user_id', userId)
          .order('date', ascending: false);

      return (response as List)
          .map((json) => ProgressModel.fromJson(json))
          .toList();
    } catch (e) {
      print('Error getting progress list: $e');
      return [];
    }
  }

  // READ - Ambil progress by ID
  Future<ProgressModel?> getProgressById(String progressId) async {
    try {
      final response = await _supabase
          .from('skin_progress')
          .select()
          .eq('id', progressId)
          .single();

      return ProgressModel.fromJson(response);
    } catch (e) {
      print('Error getting progress by ID: $e');
      return null;
    }
  }

  // UPDATE - Update progress
  Future<bool> updateProgress(
      String progressId, Map<String, dynamic> updates) async {
    try {
      await _supabase
          .from('skin_progress')
          .update(updates)
          .eq('id', progressId);

      return true;
    } catch (e) {
      print('Error updating progress: $e');
      return false;
    }
  }

  // DELETE - Hapus progress
  Future<bool> deleteProgress(String progressId) async {
    try {
      await _supabase.from('skin_progress').delete().eq('id', progressId);

      return true;
    } catch (e) {
      print('Error deleting progress: $e');
      return false;
    }
  }

  // UPLOAD PHOTO - Upload foto progress ke storage
  Future<String?> uploadProgressPhoto(
      String userId, Uint8List imageBytes) async {
    try {
      // Generate unique filename
      final fileName = '${const Uuid().v4()}.jpg';
      final path = '$userId/$fileName';

      // Upload ke bucket 'progress_photos'
      await _supabase.storage.from('progress_photos').uploadBinary(
            path,
            imageBytes,
            fileOptions: const FileOptions(
              upsert: true,
              contentType: 'image/jpeg',
            ),
          );

      // Get public URL
      final publicUrl =
          _supabase.storage.from('progress_photos').getPublicUrl(path);

      return publicUrl;
    } catch (e) {
      print('Error uploading progress photo: $e');
      return null;
    }
  }

  // GET STATS - Hitung statistik progress
  Future<Map<String, dynamic>> getProgressStats(String userId) async {
    try {
      final progressList = await getProgressList(userId);

      if (progressList.isEmpty) {
        return {
          'total': 0,
          'average_score': 0,
          'improvement': 0,
        };
      }

      // Calculate average score
      final scores = progressList.map((p) => p.averageScore).toList();
      final avgScore = scores.reduce((a, b) => a + b) / scores.length;

      // Calculate improvement (latest - oldest)
      final improvement =
          progressList.length > 1 ? scores.first - scores.last : 0;

      return {
        'total': progressList.length,
        'average_score': avgScore.round(),
        'improvement': improvement,
      };
    } catch (e) {
      print('Error getting progress stats: $e');
      return {'total': 0, 'average_score': 0, 'improvement': 0};
    }
  }

  // GET LATEST - Ambil progress terbaru
  Future<ProgressModel?> getLatestProgress(String userId) async {
    try {
      final response = await _supabase
          .from('skin_progress')
          .select()
          .eq('user_id', userId)
          .order('date', ascending: false)
          .limit(1)
          .maybeSingle();

      if (response == null) return null;
      return ProgressModel.fromJson(response);
    } catch (e) {
      print('Error getting latest progress: $e');
      return null;
    }
  }

  // COMPARE - Bandingkan 2 progress (before/after)
  Future<Map<String, dynamic>?> compareProgress(
    String progressId1,
    String progressId2,
  ) async {
    try {
      final progress1 = await getProgressById(progressId1);
      final progress2 = await getProgressById(progressId2);

      if (progress1 == null || progress2 == null) return null;

      return {
        'before': progress1,
        'after': progress2,
        'texture_change':
            (progress2.textureScore ?? 0) - (progress1.textureScore ?? 0),
        'acne_change': (progress2.acneScore ?? 0) - (progress1.acneScore ?? 0),
        'hydration_change':
            (progress2.hydrationScore ?? 0) - (progress1.hydrationScore ?? 0),
        'overall_change': progress2.averageScore - progress1.averageScore,
      };
    } catch (e) {
      print('Error comparing progress: $e');
      return null;
    }
  }
}
