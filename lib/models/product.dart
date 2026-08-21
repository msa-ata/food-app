class Product {
  final int id;
  final String name;
  final String category;
  final String area;
  final String instructions;
  final String image;
  final List<String> ingredients;
  final List<String> measures;
  final double price;
  final bool isDetailed;

  Product({
    required this.id,
    required this.name,
    required this.category,
    required this.area,
    required this.instructions,
    required this.image,
    required this.ingredients,
    required this.measures,
    required this.price,
    required this.isDetailed,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    final int id = int.tryParse(json['idMeal'] ?? '0') ?? 0;
    final List<Map<String, String>> ingredientRows = _readIngredientRows(json);

    return Product(
      id: id,
      name: json['strMeal'] ?? 'Unnamed meal',
      category: json['strCategory'] ?? 'Other',
      area: json['strArea'] ?? 'Unknown',
      instructions: json['strInstructions'] ?? 'No instructions found.',
      image: json['strMealThumb'] ?? '',
      ingredients: ingredientRows.map((row) => row['ingredient']!).toList(),
      measures: ingredientRows.map((row) => row['measure']!).toList(),
      price: _createPrice(id),
      isDetailed: true,
    );
  }

  factory Product.fromCategoryJson(Map<String, dynamic> json, String category) {
    final int id = int.tryParse(json['idMeal'] ?? '0') ?? 0;

    return Product(
      id: id,
      name: json['strMeal'] ?? 'Unnamed meal',
      category: category,
      area: 'Unknown',
      instructions: '',
      image: json['strMealThumb'] ?? '',
      ingredients: const [],
      measures: const [],
      price: _createPrice(id),
      isDetailed: false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'area': area,
      'instructions': instructions,
      'image': image,
      'ingredients': ingredients,
      'measures': measures,
      'price': price,
      'isDetailed': isDetailed,
    };
  }

  String get thumbnailImage {
    if (image.isEmpty) {
      return image;
    }

    return '$image/small';
  }

  static double _createPrice(int id) {
    final int basePrice = 180 + (id % 8) * 15;
    return basePrice.toDouble();
  }

  static List<Map<String, String>> _readIngredientRows(
    Map<String, dynamic> json,
  ) {
    final List<Map<String, String>> ingredientRows = [];

    for (int index = 1; index <= 20; index++) {
      final String ingredient = (json['strIngredient$index'] ?? '').trim();
      final String measure = (json['strMeasure$index'] ?? '').trim();

      if (ingredient.isNotEmpty) {
        ingredientRows.add({'ingredient': ingredient, 'measure': measure});
      }
    }

    return ingredientRows;
  }
}
