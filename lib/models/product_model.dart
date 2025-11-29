class ProductModel {
  final String id;
  final String userId;
  final String name;
  final String? brand;
  final String? category;
  final String? ingredients;
  final double? price;
  final String? imageUrl;
  final double? rating;
  final String? notes;
  final DateTime createdAt;

  ProductModel({
    required this.id,
    required this.userId,
    required this.name,
    this.brand,
    this.category,
    this.ingredients,
    this.price,
    this.imageUrl,
    this.rating,
    this.notes,
    required this.createdAt,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] ?? '',
      userId: json['user_id'] ?? '',
      name: json['name'] ?? 'Unnamed Product',
      brand: json['brand'],
      category: json['category'],
      ingredients: json['ingredients'],
      price: json['price']?.toDouble(),
      imageUrl: json['image_url'],
      rating: json['rating']?.toDouble(),
      notes: json['notes'],
      createdAt: DateTime.parse(
          json['created_at'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'name': name,
      'brand': brand,
      'category': category,
      'ingredients': ingredients,
      'price': price,
      'image_url': imageUrl,
      'rating': rating,
      'notes': notes,
    };
  }
}
