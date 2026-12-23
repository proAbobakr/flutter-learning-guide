/// URL handling, one function per part of the shop.
library;

import 'contracts.dart';
import 'order_processor.dart';

ShopException _notFound() => ShopException(404, 'Not found');

T _field<T>(Map<String, dynamic> body, String name) {
  final value = body[name];
  if (value is T) return value;
  throw ShopException(400, 'Missing or invalid field: $name');
}

Future<Object?> productRoutes(
        Catalog catalog, String method, List<String> path) async =>
    switch ((method, path)) {
      ('GET', ['products']) => [
          for (final p in await catalog.all()) p.toJson()
        ],
      ('GET', ['products', final id]) => (await catalog.byId(id)).toJson(),
      _ => throw _notFound(),
    };

Future<Object?> orderRoutes(OrderProcessor orders, String method,
    List<String> path, Map<String, dynamic> body, String? key) async {
  switch ((method, path)) {
    case ('GET', ['orders']):
      return [for (final o in orders.orders) o.toJson()];
    case ('POST', ['orders']):
      if (key == null || key.isEmpty) {
        throw ShopException(400, 'Idempotency-Key header is required');
      }
      final order = await orders.place(
          key, _field(body, 'productId'), _field(body, 'quantity'));
      return order.toJson();
    default:
      throw _notFound();
  }
}

Future<Object?> inventoryRoutes(Inventory inventory, String method,
    List<String> path, Map<String, dynamic> body) async {
  switch ((method, path)) {
    case ('POST', ['reservations']):
      await inventory.reserve(_field(body, 'orderId'),
          _field(body, 'productId'), _field(body, 'quantity'));
    case ('POST', ['reservations', final id, 'release']):
      await inventory.release(id);
    default:
      throw _notFound();
  }
  return {'ok': true};
}

Future<Object?> paymentRoutes(Payments payments, String method,
    List<String> path, Map<String, dynamic> body) async {
  switch ((method, path)) {
    case ('POST', ['charges']):
      await payments.charge(
          _field(body, 'orderId'), _field(body, 'amountCents'));
    case ('POST', ['charges', final id, 'refund']):
      await payments.refund(id);
    default:
      throw _notFound();
  }
  return {'ok': true};
}
