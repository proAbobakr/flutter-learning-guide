/// The boundaries between the parts of the shop.
///
/// The monolith implements these with plain objects (method calls).
/// The microservices implement them with HTTP clients (network calls).
/// [OrderProcessor] cannot tell which one it got.
library;

/// An error with an HTTP status, so both architectures answer the same way.
class ShopException implements Exception {
  ShopException(this.status, this.message);
  final int status;
  final String message;

  @override
  String toString() => 'ShopException($status): $message';
}

class Product {
  const Product(this.id, this.name, this.priceCents);
  final String id;
  final String name;
  final int priceCents;

  Map<String, Object?> toJson() =>
      {'id': id, 'name': name, 'priceCents': priceCents};

  factory Product.fromJson(Map<String, dynamic> j) =>
      Product(j['id'] as String, j['name'] as String, j['priceCents'] as int);
}

abstract interface class Catalog {
  Future<List<Product>> all();
  Future<Product> byId(String id);
}

abstract interface class Inventory {
  /// Holds stock for an order. Safe to call twice with the same [orderId].
  Future<void> reserve(String orderId, String productId, int quantity);

  /// Gives the stock back. Safe to call even if nothing was reserved.
  Future<void> release(String orderId);
}

abstract interface class Payments {
  /// Takes money. Safe to call twice with the same [orderId].
  Future<void> charge(String orderId, int amountCents);

  /// Cancels a charge, including one that has not arrived yet.
  Future<void> refund(String orderId);
}
