/// Business rules. No HTTP here, so both architectures share this file.
library;

import 'contracts.dart';

class InMemoryCatalog implements Catalog {
  final _products = const [
    Product('keyboard', 'Mechanical keyboard', 8900),
    Product('monitor', '27-inch monitor', 32900),
    Product('laptop', 'Developer laptop', 189900),
  ];

  @override
  Future<List<Product>> all() async => _products;

  @override
  Future<Product> byId(String id) async => _products.firstWhere(
        (p) => p.id == id,
        orElse: () => throw ShopException(404, 'Unknown product: $id'),
      );
}

class InMemoryInventory implements Inventory {
  final stock = <String, int>{'keyboard': 5, 'monitor': 3, 'laptop': 2};
  final _held = <String, (String, int)>{};
  final _released = <String>{};

  @override
  Future<void> reserve(String orderId, String productId, int quantity) async {
    // A reserve that arrives after its release must not hold stock forever.
    if (_released.contains(orderId)) {
      throw ShopException(409, 'Order was already cancelled');
    }
    if (_held.containsKey(orderId)) return;
    final left = stock[productId] ?? 0;
    if (left < quantity) throw ShopException(409, 'Out of stock');
    stock[productId] = left - quantity;
    _held[orderId] = (productId, quantity);
  }

  @override
  Future<void> release(String orderId) async {
    _released.add(orderId);
    final held = _held.remove(orderId);
    if (held == null) return;
    final (productId, quantity) = held;
    stock[productId] = stock[productId]! + quantity;
  }
}

class InMemoryPayments implements Payments {
  /// Charges above this are declined, so you can watch the rollback.
  static const limitCents = 100000;

  final charges = <String, int>{};
  final _refunded = <String>{};

  @override
  Future<void> charge(String orderId, int amountCents) async {
    if (_refunded.contains(orderId)) {
      throw ShopException(409, 'Order was already cancelled');
    }
    if (amountCents > limitCents) {
      throw ShopException(402, 'Card declined: over the 1000.00 limit');
    }
    charges[orderId] = amountCents;
  }

  @override
  Future<void> refund(String orderId) async {
    _refunded.add(orderId);
    charges.remove(orderId);
  }
}
