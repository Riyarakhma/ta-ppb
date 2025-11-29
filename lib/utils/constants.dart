class AppConstants {
  // Categories
  static const List<String> skinTypes = [
    'Oily',
    'Dry',
    'Combination',
    'Sensitive',
    'Normal'
  ];

  static const List<String> productCategories = [
    'Cleanser',
    'Toner',
    'Serum',
    'Moisturizer',
    'Sunscreen',
    'Mask',
    'Other'
  ];

  // Glow Levels
  static const Map<int, String> glowLevels = {
    1: '🌱 Dewy Baby',
    2: '✨ Fresh Glow',
    3: '💧 Hydrated',
    4: '🌸 Blooming',
    5: '🌟 Radiant',
    6: '💎 Crystal Clear',
    7: '🦋 Glowing',
    8: '👑 Royal Skin',
    9: '🌙 Moonlight',
    10: '✨ Glass Skin Queen',
  };

  // Points
  static const int pointsPerRoutine = 10;
  static const int pointsPerProgress = 20;
}
