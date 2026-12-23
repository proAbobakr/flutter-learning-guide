/// The same contracts as domain.dart, implemented over the network.
library;

import 'contracts.dart';
import 'http.dart';

class RemoteCatalog implements Catalog {
  RemoteCatalog(this.client);
  final ServiceClient client;

  @override
  Future<List<Product>> all() async => [
        for (final j in await client.call('GET', '/products') as List)
          Product.fromJson(j as Map<String, dynamic>)
      ];

  @override
  Future<Product> byId(String id) async => Product.fromJson(await client.call(
      'GET', '/products/${Uri.encodeComponent(id)}') as Map<String, dynamic>);
}

class RemoteInventory implements Inventory {
  RemoteInventory(this.client);
  final ServiceClient client;

  @override
  Future<void> reserve(String orderId, String productId, int quantity) =>
      client.call('POST', '/reservations', body: {
        'orderId': orderId,
        'productId': productId,
        'quantity': quantity,
      });

  @override
  Future<void> release(String orderId) =>
      client.call('POST', '/reservations/$orderId/release');
}

class RemotePayments implements Payments {
  RemotePayments(this.client);
  final ServiceClient client;

  @override
  Future<void> charge(String orderId, int amountCents) =>
      client.call('POST', '/charges',
          body: {'orderId': orderId, 'amountCents': amountCents});

  @override
  Future<void> refund(String orderId) =>
      client.call('POST', '/charges/$orderId/refund');
}
