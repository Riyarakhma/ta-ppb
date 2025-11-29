import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:file_picker/file_picker.dart';
import '../../services/product_service.dart';
import '../../models/product_model.dart';
import '../../utils/colors.dart';
import '../../utils/constants.dart';

class ProductDetailScreen extends StatefulWidget {
  final String productId;
  final String userId;

  const ProductDetailScreen({
    Key? key,
    required this.productId,
    required this.userId,
  }) : super(key: key);

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final _productService = ProductService();
  ProductModel? _product;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProduct();
  }

  Future<void> _loadProduct() async {
    setState(() => _isLoading = true);
    _product = await _productService.getProductById(widget.productId);
    setState(() => _isLoading = false);
  }

  void _showEditDialog() {
    if (_product == null) return;

    final nameController = TextEditingController(text: _product!.name);
    final brandController = TextEditingController(text: _product!.brand ?? '');
    final ingredientsController =
        TextEditingController(text: _product!.ingredients ?? '');
    final priceController =
        TextEditingController(text: _product!.price?.toString() ?? '');
    final notesController = TextEditingController(text: _product!.notes ?? '');
    String? selectedCategory = _product!.category;
    double? selectedRating = _product!.rating;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('Edit Product',
              style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: 'Product Name',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: brandController,
                  decoration: InputDecoration(
                    labelText: 'Brand',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedCategory,
                  decoration: InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  items: AppConstants.productCategories
                      .map((cat) =>
                          DropdownMenuItem(value: cat, child: Text(cat)))
                      .toList(),
                  onChanged: (value) =>
                      setDialogState(() => selectedCategory = value),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: ingredientsController,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: 'Ingredients',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: priceController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Price',
                    prefixText: 'Rp ',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<double>(
                  value: selectedRating,
                  decoration: InputDecoration(
                    labelText: 'Rating',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  items: [1.0, 2.0, 3.0, 4.0, 5.0]
                      .map((r) =>
                          DropdownMenuItem(value: r, child: Text('$r ⭐')))
                      .toList(),
                  onChanged: (value) =>
                      setDialogState(() => selectedRating = value),
                ),
                const SizedBox(height: 12),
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

                await _productService.updateProduct(widget.productId, {
                  'name': nameController.text,
                  'brand': brandController.text.isEmpty
                      ? null
                      : brandController.text,
                  'category': selectedCategory,
                  'ingredients': ingredientsController.text.isEmpty
                      ? null
                      : ingredientsController.text,
                  'price': priceController.text.isEmpty
                      ? null
                      : double.tryParse(priceController.text),
                  'rating': selectedRating,
                  'notes': notesController.text.isEmpty
                      ? null
                      : notesController.text,
                });

                _loadProduct();

                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Product updated! ✨'),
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

  void _deleteProduct() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Product?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await _productService.deleteProduct(widget.productId);
              if (mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Product deleted'),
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

    if (_product == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Product not found')),
      );
    }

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
            onPressed: _deleteProduct,
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            if (_product!.imageUrl != null)
              Image.network(
                _product!.imageUrl!,
                width: double.infinity,
                height: 300,
                fit: BoxFit.cover,
              )
            else
              Container(
                width: double.infinity,
                height: 300,
                color: AppColors.secondary.withOpacity(0.2),
                child: Icon(Icons.shopping_bag_outlined,
                    size: 80, color: AppColors.textLight),
              ),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name & Brand
                  Text(
                    _product!.name,
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                  if (_product!.brand != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      _product!.brand!,
                      style:
                          TextStyle(fontSize: 16, color: AppColors.textLight),
                    ),
                  ],
                  const SizedBox(height: 16),

                  // Category & Rating
                  Row(
                    children: [
                      if (_product!.category != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            _product!.category!,
                            style: const TextStyle(color: AppColors.primary),
                          ),
                        ),
                      const SizedBox(width: 12),
                      if (_product!.rating != null)
                        Row(
                          children: [
                            const Icon(Icons.star,
                                color: Colors.amber, size: 20),
                            const SizedBox(width: 4),
                            Text(
                              _product!.rating!.toStringAsFixed(1),
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Price
                  if (_product!.price != null) ...[
                    _buildInfoCard(
                        'Price', 'Rp ${_product!.price!.toStringAsFixed(0)}'),
                    const SizedBox(height: 12),
                  ],

                  // Ingredients
                  if (_product!.ingredients != null) ...[
                    _buildInfoCard('Key Ingredients', _product!.ingredients!),
                    const SizedBox(height: 12),
                  ],

                  // Notes
                  if (_product!.notes != null) ...[
                    _buildInfoCard('Notes', _product!.notes!),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(String title, String content) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              content,
              style: const TextStyle(fontSize: 14, color: AppColors.textDark),
            ),
          ],
        ),
      ),
    );
  }
}
