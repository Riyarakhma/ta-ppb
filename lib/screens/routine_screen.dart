import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/routine_service.dart';
import '../services/profile_service.dart';
import '../models/routine_model.dart';
import '../utils/colors.dart';
import '../utils/constants.dart';
import '../widgets/routine_checklist.dart';

class RoutineScreen extends StatefulWidget {
  final String userId;

  const RoutineScreen({Key? key, required this.userId}) : super(key: key);

  @override
  State<RoutineScreen> createState() => _RoutineScreenState();
}

class _RoutineScreenState extends State<RoutineScreen> {
  final _routineService = RoutineService();
  final _profileService = ProfileService();
  RoutineModel? _routine;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRoutine();
  }

  Future<void> _loadRoutine() async {
    setState(() => _isLoading = true);
    _routine = await _routineService.getTodayRoutine(widget.userId);

    // Create if doesn't exist
    if (_routine == null) {
      _routine = RoutineModel(
        id: '',
        userId: widget.userId,
        date: DateTime.now(),
        createdAt: DateTime.now(),
      );
      final created = await _routineService.upsertRoutine(_routine!);
      if (created != null) {
        _routine = created;
      }
    }

    setState(() => _isLoading = false);
  }

  Future<void> _toggleStep(String step, bool currentValue) async {
    final newRoutine = RoutineModel(
      id: _routine!.id,
      userId: _routine!.userId,
      date: _routine!.date,
      cleanserDone: step == 'cleanser' ? !currentValue : _routine!.cleanserDone,
      tonerDone: step == 'toner' ? !currentValue : _routine!.tonerDone,
      serumDone: step == 'serum' ? !currentValue : _routine!.serumDone,
      moisturizerDone:
          step == 'moisturizer' ? !currentValue : _routine!.moisturizerDone,
      sunscreenDone:
          step == 'sunscreen' ? !currentValue : _routine!.sunscreenDone,
      createdAt: _routine!.createdAt,
    );

    final updated = await _routineService.upsertRoutine(newRoutine);

    if (updated != null) {
      setState(() => _routine = updated);

      // Award points if completing
      if (!currentValue && updated.isComplete) {
        await _profileService.updateGlowPoints(
          widget.userId,
          AppConstants.pointsPerRoutine,
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                  'Routine completed! +${AppConstants.pointsPerRoutine} glow points! ✨'),
              backgroundColor: AppColors.success,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Daily Routine',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textDark,
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: _loadRoutine,
        color: AppColors.primary,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Progress Card
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: _routine!.isComplete
                      ? LinearGradient(
                          colors: [
                            AppColors.success.withOpacity(0.1),
                            AppColors.success.withOpacity(0.05),
                          ],
                        )
                      : null,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Text(
                      '${_routine!.completionPercentage}%',
                      style: GoogleFonts.poppins(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: _routine!.isComplete
                            ? AppColors.success
                            : AppColors.primary,
                      ),
                    ),
                    Text(
                      _routine!.isComplete ? 'Complete! 🎉' : 'In Progress',
                      style: TextStyle(
                        fontSize: 16,
                        color: AppColors.textLight,
                      ),
                    ),
                    const SizedBox(height: 16),
                    LinearProgressIndicator(
                      value: _routine!.completionPercentage / 100,
                      backgroundColor: AppColors.secondary.withOpacity(0.2),
                      color: _routine!.isComplete
                          ? AppColors.success
                          : AppColors.primary,
                      borderRadius: BorderRadius.circular(8),
                      minHeight: 12,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Checklist Title
            Text(
              'Your Routine',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 16),

            // Checklist Items
            RoutineChecklistItem(
              title: 'Cleanser',
              icon: Icons.water_drop_rounded,
              isDone: _routine!.cleanserDone,
              onTap: () => _toggleStep('cleanser', _routine!.cleanserDone),
            ),
            const SizedBox(height: 12),

            RoutineChecklistItem(
              title: 'Toner',
              icon: Icons.opacity_rounded,
              isDone: _routine!.tonerDone,
              onTap: () => _toggleStep('toner', _routine!.tonerDone),
            ),
            const SizedBox(height: 12),

            RoutineChecklistItem(
              title: 'Serum',
              icon: Icons.science_rounded,
              isDone: _routine!.serumDone,
              onTap: () => _toggleStep('serum', _routine!.serumDone),
            ),
            const SizedBox(height: 12),

            RoutineChecklistItem(
              title: 'Moisturizer',
              icon: Icons.spa_rounded,
              isDone: _routine!.moisturizerDone,
              onTap: () =>
                  _toggleStep('moisturizer', _routine!.moisturizerDone),
            ),
            const SizedBox(height: 12),

            RoutineChecklistItem(
              title: 'Sunscreen',
              icon: Icons.wb_sunny_rounded,
              isDone: _routine!.sunscreenDone,
              onTap: () => _toggleStep('sunscreen', _routine!.sunscreenDone),
            ),

            const SizedBox(height: 24),

            // Tips Card
            if (!_routine!.isComplete)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.primary.withOpacity(0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.lightbulb_outline, color: AppColors.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Complete your routine to earn glow points! ✨',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textDark,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
