enum PaymentMethod {
  cashOnDelivery('Cash on Delivery'),
  upi('UPI Payment');

  const PaymentMethod(this.label);

  final String label;

  static PaymentMethod fromName(String name) {
    return PaymentMethod.values.firstWhere(
      (method) => method.name == name,
      orElse: () => PaymentMethod.cashOnDelivery,
    );
  }
}

enum OrderStatus {
  placed('Placed'),
  processing('Processing'),
  delivered('Delivered');

  const OrderStatus(this.label);

  final String label;

  OrderStatus? get next {
    switch (this) {
      case OrderStatus.placed:
        return OrderStatus.processing;
      case OrderStatus.processing:
        return OrderStatus.delivered;
      case OrderStatus.delivered:
        return null;
    }
  }

  static OrderStatus fromName(String name) {
    return OrderStatus.values.firstWhere(
      (status) => status.name == name,
      orElse: () => OrderStatus.placed,
    );
  }
}

class OrderItem {
  const OrderItem({
    required this.productId,
    required this.productName,
    required this.imageAsset,
    required this.unitPrice,
    required this.quantity,
  });

  final String productId;
  final String productName;
  final String imageAsset;
  final double unitPrice;
  final int quantity;

  double get subtotal => unitPrice * quantity;

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      productId: json['productId'] as String,
      productName: json['productName'] as String,
      imageAsset: json['imageAsset'] as String,
      unitPrice: (json['unitPrice'] as num).toDouble(),
      quantity: json['quantity'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'productName': productName,
      'imageAsset': imageAsset,
      'unitPrice': unitPrice,
      'quantity': quantity,
    };
  }
}

class Order {
  const Order({
    required this.id,
    required this.items,
    required this.totalAmount,
    required this.paymentMethod,
    required this.status,
    required this.createdAt,
    this.upiId,
  });

  final String id;
  final List<OrderItem> items;
  final double totalAmount;
  final PaymentMethod paymentMethod;
  final OrderStatus status;
  final DateTime createdAt;
  final String? upiId;

  int get totalQuantity => items.fold(0, (sum, item) => sum + item.quantity);

  Order copyWith({
    OrderStatus? status,
  }) {
    return Order(
      id: id,
      items: items,
      totalAmount: totalAmount,
      paymentMethod: paymentMethod,
      status: status ?? this.status,
      createdAt: createdAt,
      upiId: upiId,
    );
  }

  factory Order.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>;
    return Order(
      id: json['id'] as String,
      items: rawItems
          .map((item) => OrderItem.fromJson(item as Map<String, dynamic>))
          .toList(),
      totalAmount: (json['totalAmount'] as num).toDouble(),
      paymentMethod: PaymentMethod.fromName(json['paymentMethod'] as String),
      status: OrderStatus.fromName(json['status'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
      upiId: json['upiId'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'items': items.map((item) => item.toJson()).toList(),
      'totalAmount': totalAmount,
      'paymentMethod': paymentMethod.name,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
      if (upiId != null) 'upiId': upiId,
    };
  }
}
