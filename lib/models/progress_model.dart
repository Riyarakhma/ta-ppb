class ProgressModel {
  final String id;
  final String userId;
  final DateTime date;
  final String? photoUrl;
  final int? textureScore;
  final int? acneScore;
  final int? hydrationScore;
  final String? notes;
  final DateTime createdAt;

  ProgressModel({
    required this.id,
    required this.userId,
    required this.date,
    this.photoUrl,
    this.textureScore,
    this.acneScore,
    this.hydrationScore,
    this.notes,
    required this.createdAt,
  });

  factory ProgressModel.fromJson(Map<String, dynamic> json) {
    return ProgressModel(
      id: json['id'] ?? '',
      userId: json['user_id'] ?? '',
      date: DateTime.parse(json['date'] ?? DateTime.now().toIso8601String()),
      photoUrl: json['photo_url'],
      textureScore: json['texture_score'],
      acneScore: json['acne_score'],
      hydrationScore: json['hydration_score'],
      notes: json['notes'],
      createdAt: DateTime.parse(
          json['created_at'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'date': date.toIso8601String().split('T')[0],
      'photo_url': photoUrl,
      'texture_score': textureScore,
      'acne_score': acneScore,
      'hydration_score': hydrationScore,
      'notes': notes,
    };
  }

  int get averageScore {
    List<int> scores = [];
    if (textureScore != null) scores.add(textureScore!);
    if (acneScore != null) scores.add(acneScore!);
    if (hydrationScore != null) scores.add(hydrationScore!);

    if (scores.isEmpty) return 0;
    return (scores.reduce((a, b) => a + b) / scores.length).round();
  }
}
