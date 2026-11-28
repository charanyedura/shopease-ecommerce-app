import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../../data/dummy_products.dart';
import '../../../data/services/local_storage_service.dart';
import '../../../domain/models/cart_item.dart';
import '../../../domain/models/order.dart';
import '../../../domain/models/product.dart';

class StoreViewModel extends ChangeNotifier {
  StoreViewModel({
    required this._storageService,
    this._products = dummyProducts,
  });

  final LocalStorageService _storageService;
  final List<Product> _products;
  final Random _random = Random();

  final List<CartItem> _cartItems = [];
  final List<Order> _orders = [];

  String _selectedCategory = 'All';
  String _searchQuery = '';
  bool _isLoaded = false;

  List<Product> get products => List.unmodifiable(_products);
  List<CartItem> get cartItems => List.unmodifiable(_cartItems);
  List<Order> get orders => List.unmodifiable(_orders);
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  bool get isLoaded => _isLoaded;

  List<String> get categories {
    final seen = <String>{'All'};
    for (final product in _products) {
      seen.add(product.category);
    }
    return seen.toList();
  }

  List<Product> get filteredProducts {
    final query = _searchQuery.trim().toLowerCase();
    return _products.where((product) {
      final matchesCategory =
          _selectedCategory == 'All' || product.category == _selectedCategory;
      final matchesQuery = query.isEmpty ||
          product.name.toLowerCase().contains(query) ||
          product.category.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  int get cartItemCount =>
      _cartItems.fold(0, (sum, item) => sum + item.quantity);

  double get cartTotal =>
      _cartItems.fold(0, (sum, item) => sum + item.subtotal);

  int quantityForProduct(String productId) {
    for (final item in _cartItems) {
      if (item.product.id == productId) {
        return item.quantity;
      }
    }
    return 0;
  }

  Future<void> init() async {
    final loadedCart = await _storageService.loadCart();
    final loadedOrders = await _storageService.loadOrders();
    _cartItems
      ..clear()
      ..addAll(loadedCart);
    _orders
      ..clear()
      ..addAll(loadedOrders);
    _isLoaded = true;
    notifyListeners();
  }

  void setCategory(String category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> addToCart(Product product) async {
    final index =
        _cartItems.indexWhere((item) => item.product.id == product.id);
    if (index >= 0) {
      final existing = _cartItems[index];
      _cartItems[index] = existing.copyWith(quantity: existing.quantity + 1);
    } else {
      _cartItems.add(CartItem(product: product, quantity: 1));
    }
    notifyListeners();
    await _storageService.saveCart(_cartItems);
  }

  Future<void> incrementQuantity(String productId) async {
    final index =
        _cartItems.indexWhere((item) => item.product.id == productId);
    if (index < 0) return;
    final existing = _cartItems[index];
    _cartItems[index] = existing.copyWith(quantity: existing.quantity + 1);
    notifyListeners();
    await _storageService.saveCart(_cartItems);
  }

  Future<void> decrementQuantity(String productId) async {
    final index =
        _cartItems.indexWhere((item) => item.product.id == productId);
    if (index < 0) return;
    final existing = _cartItems[index];
    if (existing.quantity <= 1) {
      _cartItems.removeAt(index);
    } else {
      _cartItems[index] = existing.copyWith(quantity: existing.quantity - 1);
    }
    notifyListeners();
    await _storageService.saveCart(_cartItems);
  }

  Future<void> removeFromCart(String productId) async {
    final before = _cartItems.length;
    _cartItems.removeWhere((item) => item.product.id == productId);
    if (_cartItems.length == before) return;
    notifyListeners();
    await _storageService.saveCart(_cartItems);
  }

  Future<Order> placeOrder({
    required PaymentMethod paymentMethod,
    String? upiId,
  }) async {
    if (_cartItems.isEmpty) {
      throw StateError('Cannot place an order with an empty cart.');
    }

    final now = DateTime.now();
    final orderItems = _cartItems
        .map(
          (item) => OrderItem(
            productId: item.product.id,
            productName: item.product.name,
            imageAsset: item.product.imageAsset,
            unitPrice: item.product.price,
            quantity: item.quantity,
          ),
        )
        .toList();

    final order = Order(
      id: _generateUniqueOrderId(now),
      items: orderItems,
      totalAmount: cartTotal,
      paymentMethod: paymentMethod,
      upiId: paymentMethod == PaymentMethod.upi ? upiId?.trim() : null,
      status: OrderStatus.placed,
      createdAt: now,
    );

    _orders.insert(0, order);
    _cartItems.clear();
    notifyListeners();

    await Future.wait([
      _storageService.saveOrders(_orders),
      _storageService.saveCart(_cartItems),
    ]);

    return order;
  }

  Future<void> advanceOrderStatus(String orderId) async {
    final index = _orders.indexWhere((order) => order.id == orderId);
    if (index < 0) return;
    final current = _orders[index];
    final nextStatus = current.status.next;
    if (nextStatus == null) return;
    _orders[index] = current.copyWith(status: nextStatus);
    notifyListeners();
    await _storageService.saveOrders(_orders);
  }

  String _generateUniqueOrderId(DateTime timestamp) {
    final datePart =
        '${timestamp.year}${timestamp.month.toString().padLeft(2, '0')}${timestamp.day.toString().padLeft(2, '0')}';
    while (true) {
      final suffix = (1000 + _random.nextInt(9000)).toString();
      final candidate = 'ORD-$datePart-$suffix';
      if (!_orders.any((order) => order.id == candidate)) {
        return candidate;
      }
    }
  }
}
