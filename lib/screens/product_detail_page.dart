import 'package:flutter/material.dart';

import '../models/product.dart';
import '../services/product_service.dart';

class ProductDetailPage extends StatefulWidget {
  final Product product;
  final ProductService productService;
  final Function(Product product) onAddToCart;
  final Function(Product product) onProductLoaded;

  const ProductDetailPage({
    super.key,
    required this.product,
    required this.productService,
    required this.onAddToCart,
    required this.onProductLoaded,
  });

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  late Product product;
  bool isLoadingDetails = false;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    product = widget.product;

    if (!product.isDetailed) {
      loadProductDetails();
    }
  }

  Future<void> loadProductDetails() async {
    setState(() {
      isLoadingDetails = true;
      errorMessage = '';
    });

    try {
      final Product loadedProduct = await widget.productService
          .fetchProductDetail(product.id);

      setState(() {
        product = loadedProduct;
        isLoadingDetails = false;
      });

      widget.onProductLoaded(loadedProduct);
    } catch (error) {
      setState(() {
        errorMessage = 'Failed to load meal details.';
        isLoadingDetails = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(product.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: _buildProductImage(),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: Text(
                  product.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                '${product.price.toStringAsFixed(0)} TL',
                style: const TextStyle(
                  fontSize: 22,
                  color: Colors.deepOrange,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              Chip(
                avatar: const Icon(Icons.category_outlined, size: 18),
                label: Text(product.category),
                backgroundColor: Colors.orange.shade50,
                side: BorderSide(color: Colors.orange.shade100),
              ),
              Chip(
                avatar: const Icon(Icons.public, size: 18),
                label: Text('${product.area} Cuisine'),
                backgroundColor: Colors.orange.shade50,
                side: BorderSide(color: Colors.orange.shade100),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Text(
            'Ingredients',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          if (isLoadingDetails) _buildDetailLoading(),
          if (errorMessage.isNotEmpty) _buildDetailError(),
          if (!isLoadingDetails && errorMessage.isEmpty)
            ..._buildIngredientTexts(),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: isLoadingDetails || errorMessage.isNotEmpty
                ? null
                : () {
                    widget.onAddToCart(product);
                  },
            icon: const Icon(Icons.add_shopping_cart),
            label: const Text('Add to Cart'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              backgroundColor: Colors.deepOrange,
              foregroundColor: Colors.white,
              textStyle: const TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailLoading() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          SizedBox(width: 10),
          Text('Loading meal details...'),
        ],
      ),
    );
  }

  Widget _buildDetailError() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(errorMessage),
        const SizedBox(height: 8),
        ElevatedButton(
          onPressed: loadProductDetails,
          child: const Text('Try Again'),
        ),
      ],
    );
  }

  Widget _buildProductImage() {
    if (product.image.isEmpty) {
      return _buildImageFallback();
    }

    return Image.network(
      product.image,
      height: 260,
      width: double.infinity,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) {
          return child;
        }

        return _buildImageFallback(isLoading: true);
      },
      errorBuilder: (context, error, stackTrace) {
        return _buildImageFallback();
      },
    );
  }

  Widget _buildImageFallback({bool isLoading = false}) {
    return Container(
      height: 260,
      color: Colors.orange.shade50,
      child: Center(
        child: isLoading
            ? const SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.restaurant, size: 52),
      ),
    );
  }

  List<Widget> _buildIngredientTexts() {
    return product.ingredients.asMap().entries.map((entry) {
      final int index = entry.key;
      final String ingredient = entry.value;
      final String measure = index < product.measures.length
          ? product.measures[index]
          : '';

      return Padding(
        padding: const EdgeInsets.only(bottom: 7),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.circle, color: Colors.deepOrange, size: 8),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '$measure $ingredient'.trim(),
                style: const TextStyle(fontSize: 15),
              ),
            ),
          ],
        ),
      );
    }).toList();
  }
}
