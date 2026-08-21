import 'package:flutter/material.dart';

import '../models/product.dart';

class CartPage extends StatefulWidget {
  final List<Product> products;
  final Map<int, int> cartQuantities;
  final Function(Product product) onIncrease;
  final Function(Product product) onDecrease;
  final VoidCallback onClearCart;

  const CartPage({
    super.key,
    required this.products,
    required this.cartQuantities,
    required this.onIncrease,
    required this.onDecrease,
    required this.onClearCart,
  });

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  List<Product> get cartProducts {
    return widget.products.where((product) {
      return widget.cartQuantities.containsKey(product.id);
    }).toList();
  }

  double get totalPrice {
    double total = 0;

    for (final Product product in cartProducts) {
      final int quantity = widget.cartQuantities[product.id] ?? 0;
      total += product.price * quantity;
    }

    return total;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cart')),
      body: cartProducts.isEmpty
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.shopping_cart_outlined,
                    color: Colors.deepOrange,
                    size: 54,
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Your cart is empty.',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 4),
                  Text('Add some delicious meals to get started.'),
                ],
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: cartProducts.length,
                    itemBuilder: (context, index) {
                      final Product product = cartProducts[index];
                      final int quantity =
                          widget.cartQuantities[product.id] ?? 0;

                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: ListTile(
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: _buildCartImage(product),
                          ),
                          title: Text(
                            product.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            '${product.price.toStringAsFixed(0)} TL x $quantity',
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                onPressed: () {
                                  setState(() {
                                    widget.onDecrease(product);
                                  });
                                },
                                icon: const Icon(Icons.remove_circle_outline),
                              ),
                              Text('$quantity'),
                              IconButton(
                                onPressed: () {
                                  setState(() {
                                    widget.onIncrease(product);
                                  });
                                },
                                icon: const Icon(Icons.add_circle_outline),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                _buildTotalArea(context),
              ],
            ),
    );
  }

  Widget _buildTotalArea(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        border: Border(top: BorderSide(color: Colors.orange.shade100)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Text(
                'Total',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              Text(
                '${totalPrice.toStringAsFixed(0)} TL',
                style: const TextStyle(
                  fontSize: 20,
                  color: Colors.deepOrange,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                setState(() {
                  widget.onClearCart();
                });
                showDialog<void>(
                  context: context,
                  builder: (context) {
                    return AlertDialog(
                      title: const Text('Order Placed'),
                      content: const Text(
                        'Your order has been placed successfully!',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context);
                            Navigator.pop(context);
                          },
                          child: const Text('OK'),
                        ),
                      ],
                    );
                  },
                );
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                backgroundColor: Colors.deepOrange,
                foregroundColor: Colors.white,
              ),
              child: const Text('Place Order'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCartImage(Product product) {
    if (product.thumbnailImage.isEmpty) {
      return _buildCartImageFallback();
    }

    return Image.network(
      product.thumbnailImage,
      width: 56,
      height: 56,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return _buildCartImageFallback();
      },
    );
  }

  Widget _buildCartImageFallback() {
    return Container(
      width: 56,
      height: 56,
      color: Colors.orange.shade50,
      child: const Icon(Icons.restaurant),
    );
  }
}
