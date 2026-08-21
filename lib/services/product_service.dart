import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/product.dart';

class ProductService {
  final String apiBaseUrl = 'https://www.themealdb.com/api/json/v1/1/';
  final Map<int, Product> _detailCache = {};

  Future<List<Product>> fetchProductsByCategory(String category) async {
    final Uri url = Uri.parse(
      '${apiBaseUrl}filter.php?c=${Uri.encodeComponent(category)}',
    );
    final http.Response response = await http.get(url);

    if (response.statusCode != 200) {
      throw Exception('Failed to load $category meals.');
    }

    final Map<String, dynamic> decodedJson = jsonDecode(response.body);
    final List<dynamic> mealList = decodedJson['meals'] ?? [];

    return mealList.map((mealJson) {
      return Product.fromCategoryJson(mealJson, category);
    }).toList();
  }

  Future<Product> fetchProductDetail(int productId) async {
    final Product? cachedProduct = _detailCache[productId];
    if (cachedProduct != null && cachedProduct.isDetailed) {
      return cachedProduct;
    }

    final Uri url = Uri.parse('${apiBaseUrl}lookup.php?i=$productId');
    final http.Response response = await http.get(url);

    if (response.statusCode != 200) {
      throw Exception('Failed to load meal details.');
    }

    final Map<String, dynamic> decodedJson = jsonDecode(response.body);
    final List<dynamic> mealList = decodedJson['meals'] ?? [];

    if (mealList.isEmpty) {
      throw Exception('Meal details not found.');
    }

    final Product product = Product.fromJson(mealList.first);
    _detailCache[product.id] = product;

    return product;
  }
}
