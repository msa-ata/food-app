import 'package:flutter/material.dart';

import '../models/product.dart';
import '../services/product_service.dart';
import '../widgets/category_chip.dart';
import '../widgets/product_card.dart';
import 'cart_page.dart';
import 'product_detail_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ProductService productService = ProductService();
  final TextEditingController searchController = TextEditingController();
  final List<String> categories = const [
    'All',
    'Beef',
    'Chicken',
    'Seafood',
    'Pasta',
    'Vegetarian',
    'Dessert',
  ];
  static const int mealsPerCategory = 8;

  List<Product> products = [];
  List<Product> allProducts = [];
  Map<String, List<Product>> categoryProductCache = {};
  Map<int, Product> cartProductsById = {};
  bool isLoading = true;
  String errorMessage = '';
  String selectedCategory = 'All';
  String searchText = '';
  Map<int, int> cartQuantities = {};

  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> loadProducts() async {
    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    try {
      final Map<int, Product> allProductsById = {};
      final Map<String, List<Product>> loadedCategoryProducts = {};

      for (final String category in categories.where((item) => item != 'All')) {
        final List<Product> categoryProducts = await productService
            .fetchProductsByCategory(category);
        final List<Product> visibleProducts = categoryProducts
            .take(mealsPerCategory)
            .toList();

        loadedCategoryProducts[category] = visibleProducts;

        for (final Product product in visibleProducts) {
          allProductsById[product.id] = product;
        }
      }

      final List<Product> loadedProducts = allProductsById.values.toList();

      setState(() {
        allProducts = loadedProducts;
        products = selectedCategory == 'All'
            ? loadedProducts
            : loadedCategoryProducts[selectedCategory] ?? loadedProducts;
        categoryProductCache = {
          'All': loadedProducts,
          ...loadedCategoryProducts,
        };
        isLoading = false;
      });
    } catch (error) {
      setState(() {
        errorMessage = 'Failed to load meals.';
        isLoading = false;
      });
    }
  }

  List<Product> get filteredProducts {
    return products.where((product) {
      final String lowerSearchText = searchText.toLowerCase();
      final bool matchesSearch = product.name.toLowerCase().contains(
        lowerSearchText,
      );

      return matchesSearch;
    }).toList();
  }

  int get cartItemCount {
    int total = 0;
    cartQuantities.forEach((productId, quantity) {
      total += quantity;
    });
    return total;
  }

  void addToCart(Product product) {
    setState(() {
      cartProductsById[product.id] = product;
      final int oldQuantity = cartQuantities[product.id] ?? 0;
      cartQuantities[product.id] = oldQuantity + 1;
    });

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('${product.name} added to cart.')));
  }

  void removeFromCart(Product product) {
    setState(() {
      final int oldQuantity = cartQuantities[product.id] ?? 0;
      if (oldQuantity <= 1) {
        cartQuantities.remove(product.id);
        cartProductsById.remove(product.id);
      } else {
        cartQuantities[product.id] = oldQuantity - 1;
      }
    });
  }

  void saveCartProduct(Product product) {
    setState(() {
      cartProductsById[product.id] = product;
    });
  }

  Future<void> selectCategory(
    String category, {
    bool forceReload = false,
  }) async {
    if (selectedCategory == category && !isLoading && !forceReload) {
      return;
    }

    setState(() {
      selectedCategory = category;
      errorMessage = '';
    });

    if (category == 'All') {
      setState(() {
        products = allProducts;
      });
      return;
    }

    final List<Product>? cachedProducts = categoryProductCache[category];
    if (cachedProducts != null && !forceReload) {
      setState(() {
        products = cachedProducts;
      });
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final List<Product> loadedProducts = await productService
          .fetchProductsByCategory(category);

      setState(() {
        categoryProductCache[category] = loadedProducts;
        products = loadedProducts;
        isLoading = false;
      });
    } catch (error) {
      setState(() {
        errorMessage = 'Failed to load meals.';
        isLoading = false;
      });
    }
  }

  void openDetailPage(Product product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) {
          return ProductDetailPage(
            product: product,
            productService: productService,
            onAddToCart: addToCart,
            onProductLoaded: saveCartProduct,
          );
        },
      ),
    );
  }

  void openCartPage() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) {
          return CartPage(
            products: cartProductsById.values.toList(),
            cartQuantities: cartQuantities,
            onIncrease: addToCart,
            onDecrease: removeFromCart,
            onClearCart: () {
              setState(() {
                cartQuantities.clear();
                cartProductsById.clear();
              });
            },
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Food App',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              IconButton(
                onPressed: openCartPage,
                icon: const Icon(Icons.shopping_cart_outlined),
              ),
              if (cartItemCount > 0)
                Positioned(
                  top: 6,
                  right: 6,
                  child: Container(
                    constraints: const BoxConstraints(
                      minWidth: 18,
                      minHeight: 18,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    decoration: const BoxDecoration(
                      color: Colors.deepOrange,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '$cartItemCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildBanner(),
            const SizedBox(height: 16),
            _buildSearchField(),
            const SizedBox(height: 18),
            const Text(
              'Categories',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            _buildCategoryList(),
            const SizedBox(height: 18),
            const Text(
              'Popular Meals',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Expanded(child: _buildProductArea()),
          ],
        ),
      ),
    );
  }

  Widget _buildBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Row(
        children: [
          Icon(Icons.local_dining, color: Colors.deepOrange, size: 34),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Discover delicious meals',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 4),
                Text('Find something you love today.'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: searchController,
      decoration: InputDecoration(
        hintText: 'Search meals...',
        prefixIcon: const Icon(Icons.search),
        filled: true,
        fillColor: Colors.grey.shade100,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
      onChanged: (value) {
        setState(() {
          searchText = value;
        });
      },
    );
  }

  Widget _buildCategoryList() {
    return SizedBox(
      height: 42,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final String category = categories[index];

          return CategoryChip(
            title: category,
            isSelected: selectedCategory == category,
            onTap: () {
              selectCategory(category);
            },
          );
        },
      ),
    );
  }

  Widget _buildProductArea() {
    if (isLoading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 12),
            Text('Loading meals...'),
          ],
        ),
      );
    }

    if (errorMessage.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.deepOrange, size: 42),
            const SizedBox(height: 8),
            const SizedBox(height: 4),
            Text(errorMessage),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () {
                if (selectedCategory == 'All') {
                  loadProducts();
                } else {
                  selectCategory(selectedCategory, forceReload: true);
                }
              },
              child: const Text('Try Again'),
            ),
          ],
        ),
      );
    }

    if (filteredProducts.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off, color: Colors.deepOrange, size: 42),
            SizedBox(height: 8),
            Text(
              'No meals found.',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 4),
            Text('Try another search or category.'),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.only(bottom: 8),
      itemCount: filteredProducts.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.78,
      ),
      itemBuilder: (context, index) {
        final Product product = filteredProducts[index];

        return ProductCard(
          product: product,
          onTap: () => openDetailPage(product),
        );
      },
    );
  }
}
