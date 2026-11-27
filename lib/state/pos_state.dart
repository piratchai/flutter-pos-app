import 'package:flutter/material.dart';
import '../models/order.dart';
import '../models/product.dart';

class PosState extends ChangeNotifier {
  static const double vatRate = 0.07;

  final List<Product> _products = [
    Product(
      id: 'p1',
      name: 'Iced Americano',
      category: 'Coffee',
      price: 65,
      icon: Icons.coffee,
      color: Colors.brown,
      stock: 40,
    ),
    Product(
      id: 'p2',
      name: 'Iced Latte',
      category: 'Coffee',
      price: 75,
      icon: Icons.local_cafe,
      color: Colors.amber.shade800,
      stock: 35,
    ),
    Product(
      id: 'p3',
      name: 'Matcha Latte',
      category: 'Tea',
      price: 85,
      icon: Icons.emoji_food_beverage,
      color: Colors.green.shade700,
      stock: 25,
    ),
    Product(
      id: 'p4',
      name: 'Thai Milk Tea',
      category: 'Tea',
      price: 60,
      icon: Icons.local_drink,
      color: Colors.orange.shade700,
      stock: 30,
    ),
    Product(
      id: 'p5',
      name: 'Croissant',
      category: 'Bakery',
      price: 55,
      icon: Icons.bakery_dining,
      color: Colors.orange.shade400,
      stock: 20,
    ),
    Product(
      id: 'p6',
      name: 'Chocolate Cake',
      category: 'Bakery',
      price: 95,
      icon: Icons.cake,
      color: Colors.brown.shade700,
      stock: 15,
    ),
    Product(
      id: 'p7',
      name: 'Club Sandwich',
      category: 'Food',
      price: 120,
      icon: Icons.lunch_dining,
      color: Colors.red.shade600,
      stock: 18,
    ),
    Product(
      id: 'p8',
      name: 'Mineral Water',
      category: 'Drinks',
      price: 20,
      icon: Icons.water_drop,
      color: Colors.blue.shade600,
      stock: 100,
    ),
  ];

  final List<CartItem> _cart = [];
  final List<PosOrder> _orders = [];

  String _selectedCategory = 'All';
  String _searchQuery = '';

  List<String> get categories {
    final cats = _products.map((p) => p.category).toSet().toList()..sort();
    return ['All', ...cats];
  }

  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;

  List<Product> get filteredProducts {
    return _products.where((p) {
      final matchesCat =
          _selectedCategory == 'All' || p.category == _selectedCategory;
      final matchesQuery = _searchQuery.isEmpty ||
          p.name.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCat && matchesQuery;
    }).toList();
  }

  List<CartItem> get cart => List.unmodifiable(_cart);
  List<PosOrder> get orders => List.unmodifiable(_orders);

  int get totalItemsInCart =>
      _cart.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal => _cart.fold(0, (sum, item) => sum + item.subtotal);
  double get tax => subtotal * vatRate;
  double get total => subtotal + tax;

  double get todaySales =>
      _orders.fold(0, (sum, order) => sum + order.total);

  void selectCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void addToCart(Product product) {
    if (product.stock <= 0) return;

    final index = _cart.indexWhere((item) => item.product.id == product.id);
    if (index >= 0) {
      if (_cart[index].quantity < product.stock) {
        _cart[index].quantity++;
      }
    } else {
      _cart.add(CartItem(product: product));
    }
    notifyListeners();
  }

  void updateQuantity(String productId, int delta) {
    final index = _cart.indexWhere((item) => item.product.id == productId);
    if (index < 0) return;

    final item = _cart[index];
    final nextQty = item.quantity + delta;
    if (nextQty <= 0) {
      _cart.removeAt(index);
    } else if (nextQty <= item.product.stock) {
      item.quantity = nextQty;
    }
    notifyListeners();
  }

  void clearCart() {
    _cart.clear();
    notifyListeners();
  }

  PosOrder completeOrder({
    required PaymentMethod paymentMethod,
    required double cashReceived,
  }) {
    final orderTotal = total;
    final change =
        paymentMethod == PaymentMethod.cash ? (cashReceived - orderTotal) : 0.0;

    final orderItems = _cart
        .map((c) => CartItem(product: c.product, quantity: c.quantity))
        .toList();

    for (final item in _cart) {
      item.product.stock -= item.quantity;
    }

    final order = PosOrder(
      id: 'ORD-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      items: orderItems,
      subtotal: subtotal,
      tax: tax,
      total: orderTotal,
      paymentMethod: paymentMethod,
      cashReceived: paymentMethod == PaymentMethod.cash ? cashReceived : orderTotal,
      change: change < 0 ? 0 : change,
      createdAt: DateTime.now(),
    );

    _orders.insert(0, order);
    _cart.clear();
    notifyListeners();
    return order;
  }
}
