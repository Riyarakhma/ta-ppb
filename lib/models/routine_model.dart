class RoutineModel {
  final String id;
  final String userId;
  final DateTime date;
  final bool cleanserDone;
  final bool tonerDone;
  final bool serumDone;
  final bool moisturizerDone;
  final bool sunscreenDone;
  final String? notes;
  final DateTime createdAt;

  RoutineModel({
    required this.id,
    required this.userId,
    required this.date,
    this.cleanserDone = false,
    this.tonerDone = false,
    this.serumDone = false,
    this.moisturizerDone = false,
    this.sunscreenDone = false,
    this.notes,
    required this.createdAt,
  });

  factory RoutineModel.fromJson(Map<String, dynamic> json) {
    return RoutineModel(
      id: json['id'] ?? '',
      userId: json['user_id'] ?? '',
      date: DateTime.parse(json['date'] ?? DateTime.now().toIso8601String()),
      cleanserDone: json['cleanser_done'] ?? false,
      tonerDone: json['toner_done'] ?? false,
      serumDone: json['serum_done'] ?? false,
      moisturizerDone: json['moisturizer_done'] ?? false,
      sunscreenDone: json['sunscreen_done'] ?? false,
      notes: json['notes'],
      createdAt: DateTime.parse(
          json['created_at'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'date': date.toIso8601String().split('T')[0],
      'cleanser_done': cleanserDone,
      'toner_done': tonerDone,
      'serum_done': serumDone,
      'moisturizer_done': moisturizerDone,
      'sunscreen_done': sunscreenDone,
      'notes': notes,
    };
  }

  int get completionPercentage {
    int done = 0;
    if (cleanserDone) done++;
    if (tonerDone) done++;
    if (serumDone) done++;
    if (moisturizerDone) done++;
    if (sunscreenDone) done++;
    return ((done / 5) * 100).round();
  }

  bool get isComplete => completionPercentage == 100;
}
