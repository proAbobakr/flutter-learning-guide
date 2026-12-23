/// Starts each process. The `bin/` files only choose ports and addresses.
library;

import 'dart:io';

import 'src/contracts.dart';
import 'src/domain.dart';
import 'src/http.dart';
import 'src/order_processor.dart';
import 'src/remote.dart';
import 'src/routes.dart';

export 'src/contracts.dart';
export 'src/domain.dart';
export 'src/http.dart' show ServiceClient;
export 'src/order_processor.dart';

/// Everything in one process: parts talk by calling methods.
Future<HttpServer> startMonolith(int port) {
  final catalog = InMemoryCatalog();
  final orders =
      OrderProcessor(catalog, InMemoryInventory(), InMemoryPayments());
  return serve('monolith', port, (method, path, body, headers) async {
    return switch (path.firstOrNull) {
      'products' => productRoutes(catalog, method, path),
      'orders' => orderRoutes(
          orders, method, path, body, headers.value('idempotency-key')),
      _ => throw ShopException(404, 'Not found'),
    };
  });
}

Future<HttpServer> startProductService(int port) {
  final catalog = InMemoryCatalog();
  return serve('products', port,
      (method, path, _, __) => productRoutes(catalog, method, path));
}

Future<HttpServer> startInventoryService(int port) {
  final inventory = InMemoryInventory();
  return serve(
      'inventory',
      port,
      (method, path, body, _) =>
          inventoryRoutes(inventory, method, path, body));
}

Future<HttpServer> startPaymentService(int port) {
  final payments = InMemoryPayments();
  return serve('payments', port,
      (method, path, body, _) => paymentRoutes(payments, method, path, body));
}

Future<HttpServer> startOrderService(int port,
    {required String products,
    required String inventory,
    required String payments}) {
  final orders = OrderProcessor(
    RemoteCatalog(ServiceClient('Product service', products)),
    RemoteInventory(ServiceClient('Inventory service', inventory)),
    RemotePayments(ServiceClient('Payment service', payments)),
  );
  return serve(
      'orders',
      port,
      (method, path, body, headers) => orderRoutes(
          orders, method, path, body, headers.value('idempotency-key')));
}

/// The only address the app knows. It forwards to the right service.
Future<HttpServer> startGateway(int port,
    {required String products, required String orders}) {
  final routes = {
    // Longer than a whole order, which may make several 2-second calls.
    'products': ServiceClient('Product service', products),
    'orders': ServiceClient('Order service', orders,
        timeout: const Duration(seconds: 12)),
  };
  return serve('gateway', port, (method, path, body, headers) async {
    final client = routes[path.firstOrNull];
    if (client == null) throw ShopException(404, 'Not found');
    final key = headers.value('idempotency-key');
    final (status, json) = await client.send(
      method,
      '/${path.map(Uri.encodeComponent).join('/')}',
      body: method == 'POST' ? body : null,
      headers: {if (key != null) 'Idempotency-Key': key},
    );
    if (status >= 400) {
      throw ShopException(status, (json as Map)['error'] as String);
    }
    return json;
  });
}
