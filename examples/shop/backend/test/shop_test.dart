import 'dart:io';

import 'package:shop_backend/shop.dart';
import 'package:test/test.dart';

String url(HttpServer s) => 'http://localhost:${s.port}';

Future<(int, Object?)> order(ServiceClient c, String key, String product,
        [int quantity = 1]) =>
    c.send('POST', '/orders',
        body: {'productId': product, 'quantity': quantity},
        headers: {'Idempotency-Key': key});

/// Behaviour the app relies on. It must hold for BOTH architectures.
void contract(ServiceClient Function() client) {
  test('lists products', () async {
    final (status, body) = await client().send('GET', '/products');
    expect(status, 200);
    expect(body, hasLength(3));
  });

  test('a retry with the same key creates only one order', () async {
    final results = await Future.wait([
      order(client(), 'same', 'keyboard'),
      order(client(), 'same', 'keyboard'),
    ]);
    expect((results[0].$2 as Map)['id'], (results[1].$2 as Map)['id']);
    expect((await client().send('GET', '/orders')).$2, hasLength(1));
  });

  test('a declined card gives the stock back', () async {
    expect((await order(client(), 'a', 'laptop')).$1, 402);
    // Only 2 laptops exist. A leak would turn the third try into a 409.
    expect((await order(client(), 'b', 'laptop')).$1, 402);
    expect((await order(client(), 'c', 'laptop')).$1, 402);
  });

  test('cannot oversell', () async {
    expect((await order(client(), 'a', 'monitor', 3)).$1, 200);
    expect((await order(client(), 'b', 'monitor')).$1, 409);
  });

  test('rejects bad input', () async {
    expect((await order(client(), 'a', 'keyboard', 0)).$1, 400);
    expect((await order(client(), 'b', 'nothing')).$1, 404);
    expect((await client().send('POST', '/orders', body: {})).$1, 400);
  });
}

void main() {
  group('monolith', () {
    late HttpServer server;
    late ServiceClient client;
    setUp(() async {
      server = await startMonolith(0);
      client = ServiceClient('shop', url(server));
    });
    tearDown(() async {
      client.close();
      await server.close(force: true);
    });
    contract(() => client);
  });

  group('microservices', () {
    late Map<String, HttpServer> s;
    late ServiceClient client;
    setUp(() async {
      final products = await startProductService(0);
      final inventory = await startInventoryService(0);
      final payments = await startPaymentService(0);
      final orders = await startOrderService(0,
          products: url(products),
          inventory: url(inventory),
          payments: url(payments));
      final gateway =
          await startGateway(0, products: url(products), orders: url(orders));
      s = {
        'products': products,
        'inventory': inventory,
        'payments': payments,
        'orders': orders,
        'gateway': gateway,
      };
      client = ServiceClient('shop', url(gateway),
          timeout: const Duration(seconds: 15));
    });
    tearDown(() async {
      client.close();
      for (final server in s.values) {
        await server.close(force: true);
      }
    });
    contract(() => client);

    test('payments down: browsing works and stock is not leaked', () async {
      await s['payments']!.close(force: true);
      for (final key in ['a', 'b', 'c']) {
        // 3 tries at 2 laptops would end in 409 if stock leaked.
        final (status, body) = await order(client, key, 'laptop');
        expect(status, 503);
        expect((body as Map)['error'], 'Payment service is unavailable');
      }
      expect((await client.send('GET', '/products')).$1, 200);
    });

    test('order service down: only ordering fails', () async {
      await s['orders']!.close(force: true);
      expect((await order(client, 'a', 'keyboard')).$1, 503);
      expect((await client.send('GET', '/products')).$1, 200);
    });
  });
}
