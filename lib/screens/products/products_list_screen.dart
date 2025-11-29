import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:file_picker/file_picker.dart';
import '../../services/product_service.dart';
import '../../models/product_model.dart';
import '../../utils/colors.dart';
import '../../utils/constants.dart';
import '../../widgets/product_card.dart';
import 'product_detail_screen.dart';

class ProductsListScreen extends StatefulWidget {
  final String userId;

  const ProductsListScreen({Key? key, required this.userId}) : super(key: key);

  @override
  State<ProductsListScreen> createState() => _ProductsListScreenState();
}

class _ProductsListScreenState extends State<ProductsListScreen> {
  final _productService = ProductService();
  List<ProductModel> _products = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    setState(() => _isLoading = true);
    _products = await _productService.getProducts(widget.userId);
    setState(() => _isLoading = false);
  }

  void _showAddProductDialog() {
    final nameController = TextEditingController();
    final brandController = TextEditingController();
    final ingredientsController = TextEditingController();
    final priceController = TextEditingController();
    final notesController = TextEditingController();
    String? selectedCategory;
    double? selectedRating;
    Uint8List? imageBytes;
    String? imageFileName;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(
            'Add New Product',
            style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Image Picker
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
                    height: 120,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.secondary.withOpacity(0.2),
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
                              Icon(Icons.add_photo_alternate,
                                  size: 40, color: AppColors.primary),
                              const SizedBox(height: 8),
                              Text('Tap to add photo',
                                  style: TextStyle(color: AppColors.textLight)),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: 'Product Name *',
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
                    labelText: 'Key Ingredients',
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
                if (nameController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please enter product name')),
                  );
                  return;
                }

                Navigator.pop(context);

                // Upload image if exists
                String? imageUrl;
                if (imageBytes != null) {
                  imageUrl = await _productService.uploadProductImage(
                    widget.userId,
                    imageBytes!,
                  );
                }

                // Create product
                final product = ProductModel(
                  id: '',
                  userId: widget.userId,
                  name: nameController.text,
                  brand: brandController.text.isEmpty
                      ? null
                      : brandController.text,
                  category: selectedCategory,
                  ingredients: ingredientsController.text.isEmpty
                      ? null
                      : ingredientsController.text,
                  price: priceController.text.isEmpty
                      ? null
                      : double.tryParse(priceController.text),
                  rating: selectedRating,
                  notes: notesController.text.isEmpty
                      ? null
                      : notesController.text,
                  imageUrl: imageUrl,
                  createdAt: DateTime.now(),
                );

                await _productService.createProduct(product);
                _loadProducts();

                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Product added! 🎉'),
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
          'My Products',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textDark,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _products.isEmpty
              ? _buildEmptyState()
              : RefreshIndicator(
                  onRefresh: _loadProducts,
                  color: AppColors.primary,
                  child: GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.7,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: _products.length,
                    itemBuilder: (context, index) {
                      final product = _products[index];
                      return ProductCard(
                        product: product,
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ProductDetailScreen(
                                productId: product.id,
                                userId: widget.userId,
                              ),
                            ),
                          );
                          _loadProducts();
                        },
                      );
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddProductDialog,
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add),
        label: const Text('Add Product'),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_bag_outlined,
              size: 80, color: AppColors.textLight.withOpacity(0.5)),
          const SizedBox(height: 16),
          Text(
            'No products yet',
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add your first skincare product!',
            style: TextStyle(color: AppColors.textLight),
          ),
        ],
      ),
    );
  }
}
