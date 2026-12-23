import 'contracts.dart';

class Order {
  const Order(this.id, this.productId, this.quantity, this.totalCents);
  final String id;
  final String productId;
  final int quantity;
  final int totalCents;

  Map<String, Object?> toJson() => {
        'id': id,
        'productId': productId,
        'quantity': quantity,
        'totalCents': totalCents,
      };
}

/// Places an order as a *saga*: a chain of steps, each with an undo.
///
/// A monolith with one database could use a single transaction instead.
/// Separate services cannot, because each one owns its own data.
class OrderProcessor {
  OrderProcessor(this.catalog, this.inventory, this.payments);

  final Catalog catalog;
  final Inventory inventory;
  final Payments payments;

  final _byKey = <String, Future<Order>>{};
  final _placed = <Order>[];
  var _attempts = 0;

  List<Order> get orders => List.unmodifiable(_placed);

  /// The same [key] always yields the same order, so a phone that retries
  /// after losing signal is not charged twice. Failed attempts are forgotten.
  Future<Order> place(String key, String productId, int quantity) {
    return _byKey[key] ??= _place(productId, quantity).catchError((Object e) {
      _byKey.remove(key);
      throw e;
    });
  }

  Future<Order> _place(String productId, int quantity) async {
    if (quantity < 1) throw ShopException(400, 'Quantity must be at least 1');
    final product = await catalog.byId(productId);
    final id = 'order-${DateTime.now().microsecondsSinceEpoch}-${++_attempts}';
    final total = product.priceCents * quantity;

    final undo = <Future<void> Function()>[];
    try {
      // Register the undo first: a timed-out call may still have succeeded.
      undo.add(() => inventory.release(id));
      await inventory.reserve(id, productId, quantity);
      undo.add(() => payments.refund(id));
      await payments.charge(id, total);
    } catch (_) {
      for (final step in undo.reversed) {
        try {
          await step();
        } catch (e) {
          // Production systems store this and retry until it succeeds.
          print('COMPENSATION FAILED for $id: $e');
        }
      }
      rethrow;
    }

    final order = Order(id, productId, quantity, total);
    _placed.add(order);
    return order;
  }
}
