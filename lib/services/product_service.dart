import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../config/supabase_config.dart';
import '../models/product_model.dart';

class ProductService {
  final SupabaseClient _supabase = SupabaseConfig.client;

  // CREATE - Tambah produk skincare baru
  Future<ProductModel?> createProduct(ProductModel product) async {
    try {
      final response = await _supabase
          .from('skincare_products')
          .insert(product.toJson())
          .select()
          .single();

      return ProductModel.fromJson(response);
    } catch (e) {
      print('Error creating product: $e');
      return null;
    }
  }

  // READ - Ambil semua produk user
  Future<List<ProductModel>> getProducts(String userId) async {
    try {
      final response = await _supabase
          .from('skincare_products')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => ProductModel.fromJson(json))
          .toList();
    } catch (e) {
      print('Error getting products: $e');
      return [];
    }
  }

  // READ - Ambil produk by ID
  Future<ProductModel?> getProductById(String productId) async {
    try {
      final response = await _supabase
          .from('skincare_products')
          .select()
          .eq('id', productId)
          .single();

      return ProductModel.fromJson(response);
    } catch (e) {
      print('Error getting product by ID: $e');
      return null;
    }
  }

  // UPDATE - Update produk
  Future<bool> updateProduct(
      String productId, Map<String, dynamic> updates) async {
    try {
      await _supabase
          .from('skincare_products')
          .update(updates)
          .eq('id', productId);

      return true;
    } catch (e) {
      print('Error updating product: $e');
      return false;
    }
  }

  // DELETE - Hapus produk
  Future<bool> deleteProduct(String productId) async {
    try {
      await _supabase.from('skincare_products').delete().eq('id', productId);

      return true;
    } catch (e) {
      print('Error deleting product: $e');
      return false;
    }
  }

  // UPLOAD IMAGE - Upload foto produk ke storage
  Future<String?> uploadProductImage(
      String userId, Uint8List imageBytes) async {
    try {
      // Generate unique filename
      final fileName = '${const Uuid().v4()}.jpg';
      final path = '$userId/$fileName';

      // Upload ke bucket 'product_images'
      await _supabase.storage.from('product_images').uploadBinary(
            path,
            imageBytes,
            fileOptions: const FileOptions(
              upsert: true,
              contentType: 'image/jpeg',
            ),
          );

      // Get public URL
      final publicUrl =
          _supabase.storage.from('product_images').getPublicUrl(path);

      return publicUrl;
    } catch (e) {
      print('Error uploading product image: $e');
      return null;
    }
  }

  // SEARCH - Cari produk by name atau brand
  Future<List<ProductModel>> searchProducts(String userId, String query) async {
    try {
      final response = await _supabase
          .from('skincare_products')
          .select()
          .eq('user_id', userId)
          .or('name.ilike.%$query%,brand.ilike.%$query%')
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => ProductModel.fromJson(json))
          .toList();
    } catch (e) {
      print('Error searching products: $e');
      return [];
    }
  }

  // FILTER - Filter produk by category
  Future<List<ProductModel>> filterByCategory(
      String userId, String category) async {
    try {
      final response = await _supabase
          .from('skincare_products')
          .select()
          .eq('user_id', userId)
          .eq('category', category)
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => ProductModel.fromJson(json))
          .toList();
    } catch (e) {
      print('Error filtering products: $e');
      return [];
    }
  }
}
