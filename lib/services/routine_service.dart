import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import '../models/routine_model.dart';

class RoutineService {
  final SupabaseClient _supabase = SupabaseConfig.client;

  // CREATE or UPDATE - Buat/update routine (pakai upsert)
  Future<RoutineModel?> upsertRoutine(RoutineModel routine) async {
    try {
      final response = await _supabase
          .from('daily_routines')
          .upsert(routine.toJson())
          .select()
          .single();

      return RoutineModel.fromJson(response);
    } catch (e) {
      print('Error upserting routine: $e');
      return null;
    }
  }

  // READ - Ambil routine hari ini
  Future<RoutineModel?> getTodayRoutine(String userId) async {
    try {
      final today = DateTime.now().toIso8601String().split('T')[0];

      final response = await _supabase
          .from('daily_routines')
          .select()
          .eq('user_id', userId)
          .eq('date', today)
          .maybeSingle();

      if (response == null) return null;
      return RoutineModel.fromJson(response);
    } catch (e) {
      print('Error getting today routine: $e');
      return null;
    }
  }

  // READ - Ambil routine by date
  Future<RoutineModel?> getRoutineByDate(String userId, DateTime date) async {
    try {
      final dateStr = date.toIso8601String().split('T')[0];

      final response = await _supabase
          .from('daily_routines')
          .select()
          .eq('user_id', userId)
          .eq('date', dateStr)
          .maybeSingle();

      if (response == null) return null;
      return RoutineModel.fromJson(response);
    } catch (e) {
      print('Error getting routine by date: $e');
      return null;
    }
  }

  // READ - Ambil routine minggu ini (7 hari terakhir)
  Future<List<RoutineModel>> getWeekRoutines(String userId) async {
    try {
      final now = DateTime.now();
      final startOfWeek = now.subtract(const Duration(days: 7));

      final response = await _supabase
          .from('daily_routines')
          .select()
          .eq('user_id', userId)
          .gte('date', startOfWeek.toIso8601String().split('T')[0])
          .order('date', ascending: false);

      return (response as List)
          .map((json) => RoutineModel.fromJson(json))
          .toList();
    } catch (e) {
      print('Error getting week routines: $e');
      return [];
    }
  }

  // READ - Ambil routine bulan ini
  Future<List<RoutineModel>> getMonthRoutines(String userId) async {
    try {
      final now = DateTime.now();
      final startOfMonth = DateTime(now.year, now.month, 1);

      final response = await _supabase
          .from('daily_routines')
          .select()
          .eq('user_id', userId)
          .gte('date', startOfMonth.toIso8601String().split('T')[0])
          .order('date', ascending: false);

      return (response as List)
          .map((json) => RoutineModel.fromJson(json))
          .toList();
    } catch (e) {
      print('Error getting month routines: $e');
      return [];
    }
  }

  // UPDATE - Update single step routine
  Future<bool> updateRoutineStep(
    String userId,
    DateTime date,
    String step, // 'cleanser', 'toner', 'serum', 'moisturizer', 'sunscreen'
    bool isDone,
  ) async {
    try {
      final dateStr = date.toIso8601String().split('T')[0];

      await _supabase.from('daily_routines').upsert({
        'user_id': userId,
        'date': dateStr,
        '${step}_done': isDone,
      });

      return true;
    } catch (e) {
      print('Error updating routine step: $e');
      return false;
    }
  }

  // DELETE - Hapus routine
  Future<bool> deleteRoutine(String routineId) async {
    try {
      await _supabase.from('daily_routines').delete().eq('id', routineId);

      return true;
    } catch (e) {
      print('Error deleting routine: $e');
      return false;
    }
  }

  // GET STATS - Hitung statistik completion
  Future<Map<String, dynamic>> getRoutineStats(String userId) async {
    try {
      final routines = await getMonthRoutines(userId);

      if (routines.isEmpty) {
        return {
          'total': 0,
          'completed': 0,
          'completion_rate': 0,
        };
      }

      final completed = routines.where((r) => r.isComplete).length;
      final completionRate = (completed / routines.length * 100).round();

      return {
        'total': routines.length,
        'completed': completed,
        'completion_rate': completionRate,
      };
    } catch (e) {
      print('Error getting routine stats: $e');
      return {'total': 0, 'completed': 0, 'completion_rate': 0};
    }
  }
}
