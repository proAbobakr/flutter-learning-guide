import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

class Product {
  Product.fromJson(Map<String, dynamic> j)
    : id = j['id'] as String,
      name = j['name'] as String,
      priceCents = j['priceCents'] as int;

  final String id;
  final String name;
  final int priceCents;
}

String money(int cents) => (cents / 100).toStringAsFixed(2);

class ApiException implements Exception {
  ApiException(this.message, {required this.retryable});
  final String message;

  /// True when we do not know whether the server did the work.
  final bool retryable;
}

/// Works with the monolith and with the gateway: it sees one base URL.
class ShopApi {
  ShopApi(this.baseUrl, {http.Client? client})
    : _client = client ?? http.Client();

  final String baseUrl;
  final http.Client _client;

  Future<List<Product>> products() async {
    final json = await _send(() => _client.get(Uri.parse('$baseUrl/products')));
    return [
      for (final j in json as List) Product.fromJson(j as Map<String, dynamic>),
    ];
  }

  /// Returns the order id. Reuse [key] when retrying the same purchase.
  Future<String> order(String productId, String key) async {
    final json = await _send(
      () => _client.post(
        Uri.parse('$baseUrl/orders'),
        headers: {'Content-Type': 'application/json', 'Idempotency-Key': key},
        body: jsonEncode({'productId': productId, 'quantity': 1}),
      ),
    );
    return (json as Map<String, dynamic>)['id'] as String;
  }

  Future<Object?> _send(Future<http.Response> Function() request) async {
    final http.Response response;
    final Object? json;
    try {
      // Longer than the gateway's own limit, so its answer can reach us.
      response = await request().timeout(const Duration(seconds: 15));
      json = jsonDecode(response.body);
    } on Exception {
      throw ApiException(
        'Cannot reach the shop. Check your connection.',
        retryable: true,
      );
    }
    if (response.statusCode >= 400) {
      throw ApiException(
        (json as Map)['error'] as String,
        retryable: response.statusCode >= 500,
      );
    }
    return json;
  }
}
