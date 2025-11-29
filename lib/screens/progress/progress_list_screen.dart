import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:file_picker/file_picker.dart';
import '../../services/progress_service.dart';
import '../../models/progress_model.dart';
import '../../utils/colors.dart';
import '../../widgets/progress_card.dart';
import 'progress_detail_screen.dart';

class ProgressListScreen extends StatefulWidget {
  final String userId;

  const ProgressListScreen({Key? key, required this.userId}) : super(key: key);

  @override
  State<ProgressListScreen> createState() => _ProgressListScreenState();
}

class _ProgressListScreenState extends State<ProgressListScreen> {
  final _progressService = ProgressService();
  List<ProgressModel> _progressList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    setState(() => _isLoading = true);
    _progressList = await _progressService.getProgressList(widget.userId);
    setState(() => _isLoading = false);
  }

  void _showAddProgressDialog() {
    final notesController = TextEditingController();
    int textureScore = 5;
    int acneScore = 5;
    int hydrationScore = 5;
    Uint8List? imageBytes;
    String? imageFileName;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(
            'Add Progress Photo',
            style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Photo Picker
                InkWell(
                  onTap: () async {
                    final result = await FilePicker.platform.pickFiles(
                      type: FileType.image,
                      withData: true,
                    );
                    if (result != null && result.files.first.bytes != null) {
                      setDialogState(() {
                        imageBytes = result.files.first.bytes;
                        imageFileName = result.files.first.name;
                      });
                    }
                  },
                  child: Container(
                    height: 150,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.accent.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.primary.withOpacity(0.3),
                      ),
                    ),
                    child: imageBytes != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.memory(imageBytes!, fit: BoxFit.cover),
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_a_photo,
                                  size: 40, color: AppColors.primary),
                              const SizedBox(height: 8),
                              Text('Tap to add photo *',
                                  style: TextStyle(color: AppColors.textLight)),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: 20),

                // Texture Score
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

                // Acne Score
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

                // Hydration Score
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

                // Notes
                TextField(
                  controller: notesController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: 'Notes (optional)',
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
                if (imageBytes == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please add a photo')),
                  );
                  return;
                }

                Navigator.pop(context);

                // Upload photo
                final photoUrl = await _progressService.uploadProgressPhoto(
                  widget.userId,
                  imageBytes!,
                );

                if (photoUrl == null) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Failed to upload photo'),
                        backgroundColor: AppColors.error,
                      ),
                    );
                  }
                  return;
                }

                // Create progress
                final progress = ProgressModel(
                  id: '',
                  userId: widget.userId,
                  date: DateTime.now(),
                  photoUrl: photoUrl,
                  textureScore: textureScore,
                  acneScore: acneScore,
                  hydrationScore: hydrationScore,
                  notes: notesController.text.isEmpty
                      ? null
                      : notesController.text,
                  createdAt: DateTime.now(),
                );

                await _progressService.createProgress(progress);
                _loadProgress();

                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Progress added! 🎉'),
                      backgroundColor: AppColors.success,
                    ),
                  );
                }
              },
              style:
                  ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Skin Progress',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textDark,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _progressList.isEmpty
              ? _buildEmptyState()
              : RefreshIndicator(
                  onRefresh: _loadProgress,
                  color: AppColors.primary,
                  child: GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.65,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: _progressList.length,
                    itemBuilder: (context, index) {
                      final progress = _progressList[index];
                      return ProgressCard(
                        progress: progress,
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ProgressDetailScreen(
                                progressId: progress.id,
                                userId: widget.userId,
                              ),
                            ),
                          );
                          _loadProgress();
                        },
                      );
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddProgressDialog,
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add_a_photo),
        label: const Text('Add Progress'),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.photo_library_outlined,
              size: 80, color: AppColors.textLight.withOpacity(0.5)),
          const SizedBox(height: 16),
          Text(
            'No progress photos yet',
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Track your skin journey!',
            style: TextStyle(color: AppColors.textLight),
          ),
        ],
      ),
    );
  }
}
