import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../services/progress_service.dart';
import '../../models/progress_model.dart';
import '../../utils/colors.dart';

class ProgressDetailScreen extends StatefulWidget {
  final String progressId;
  final String userId;

  const ProgressDetailScreen({
    Key? key,
    required this.progressId,
    required this.userId,
  }) : super(key: key);

  @override
  State<ProgressDetailScreen> createState() => _ProgressDetailScreenState();
}

class _ProgressDetailScreenState extends State<ProgressDetailScreen> {
  final _progressService = ProgressService();
  ProgressModel? _progress;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    setState(() => _isLoading = true);
    _progress = await _progressService.getProgressById(widget.progressId);
    setState(() => _isLoading = false);
  }

  void _showEditDialog() {
    if (_progress == null) return;

    final notesController = TextEditingController(text: _progress!.notes ?? '');
    int textureScore = _progress!.textureScore ?? 5;
    int acneScore = _progress!.acneScore ?? 5;
    int hydrationScore = _progress!.hydrationScore ?? 5;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('Edit Progress',
              style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Skin Texture: $textureScore/10',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                Slider(
                  value: textureScore.toDouble(),
                  min: 1,
                  max: 10,
                  divisions: 9,
                  activeColor: AppColors.primary,
                  onChanged: (value) =>
                      setDialogState(() => textureScore = value.toInt()),
                ),
                const SizedBox(height: 12),
                Text('Acne Level: $acneScore/10',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                Slider(
                  value: acneScore.toDouble(),
                  min: 1,
                  max: 10,
                  divisions: 9,
                  activeColor: AppColors.primary,
                  onChanged: (value) =>
                      setDialogState(() => acneScore = value.toInt()),
                ),
                const SizedBox(height: 12),
                Text('Hydration: $hydrationScore/10',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                Slider(
                  value: hydrationScore.toDouble(),
                  min: 1,
                  max: 10,
                  divisions: 9,
                  activeColor: AppColors.primary,
                  onChanged: (value) =>
                      setDialogState(() => hydrationScore = value.toInt()),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: notesController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: 'Notes',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);

                await _progressService.updateProgress(widget.progressId, {
                  'texture_score': textureScore,
                  'acne_score': acneScore,
                  'hydration_score': hydrationScore,
                  'notes': notesController.text.isEmpty
                      ? null
                      : notesController.text,
                });

                _loadProgress();

                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Progress updated! ✨'),
                      backgroundColor: AppColors.success,
                    ),
                  );
                }
              },
              style:
                  ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              child: const Text('Update'),
            ),
          ],
        ),
      ),
    );
  }

  void _deleteProgress() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Progress?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await _progressService.deleteProgress(widget.progressId);
              if (mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Progress deleted'),
                    backgroundColor: AppColors.error,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_progress == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Progress not found')),
      );
    }

    final dateFormat = DateFormat('EEEE, dd MMMM yyyy');

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textDark,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: _showEditDialog,
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: _deleteProgress,
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Photo
            if (_progress!.photoUrl != null)
              Image.network(
                _progress!.photoUrl!,
                width: double.infinity,
                height: 400,
                fit: BoxFit.cover,
              )
            else
              Container(
                width: double.infinity,
                height: 400,
                color: AppColors.accent.withOpacity(0.2),
                child: Icon(Icons.photo_camera_outlined,
                    size: 80, color: AppColors.textLight),
              ),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Date
                  Text(
                    dateFormat.format(_progress!.date),
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Scores Card
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          _buildScoreRow(
                              'Skin Texture', _progress!.textureScore ?? 0),
                          const Divider(height: 24),
                          _buildScoreRow(
                              'Acne Level', _progress!.acneScore ?? 0),
                          const Divider(height: 24),
                          _buildScoreRow(
                              'Hydration', _progress!.hydrationScore ?? 0),
                          const Divider(height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Overall Score',
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textDark,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 8),
                                decoration: BoxDecoration(
                                  gradient: AppColors.glowGradient,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${_progress!.averageScore}/10',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Notes
                  if (_progress!.notes != null && _progress!.notes!.isNotEmpty)
                    Card(
                      elevation: 1,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Notes',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _progress!.notes!,
                              style: const TextStyle(
                                  fontSize: 14, color: AppColors.textDark),
                            ),
                          ],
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

  Widget _buildScoreRow(String label, int score) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: score / 10,
                backgroundColor: AppColors.secondary.withOpacity(0.2),
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(8),
                minHeight: 8,
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Text(
          '$score/10',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
      ],
    );
  }
}
