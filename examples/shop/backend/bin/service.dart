import 'dart:io';

import 'package:shop_backend/shop.dart';

/// Runs ONE service: `dart run bin/service.dart <name>`
Future<void> main(List<String> args) async {
  String url(String env, int port) =>
      Platform.environment[env] ?? 'http://localhost:$port';

  switch (args.firstOrNull) {
    case 'gateway':
      await startGateway(8080,
          products: url('PRODUCTS_URL', 8081), orders: url('ORDERS_URL', 8084));
    case 'products':
      await startProductService(8081);
    case 'inventory':
      await startInventoryService(8082);
    case 'payments':
      await startPaymentService(8083);
    case 'orders':
      await startOrderService(8084,
          products: url('PRODUCTS_URL', 8081),
          inventory: url('INVENTORY_URL', 8082),
          payments: url('PAYMENTS_URL', 8083));
    default:
      stderr.writeln('Usage: service.dart '
          '<gateway|products|inventory|payments|orders>');
      exit(64);
  }
  print('${args.first} is running');
}
