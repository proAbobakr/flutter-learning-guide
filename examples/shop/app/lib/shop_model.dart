import 'dart:math';

import 'package:flutter/foundation.dart';

import 'api.dart';

/// Screen state. Browsing and buying fail independently.
class ShopModel extends ChangeNotifier {
  ShopModel(this.api);
  final ShopApi api;

  List<Product> products = [];
  bool loading = false;
  String? loadError;
  String? buying;

  /// Keys of purchases whose result we never learned.
  final _pendingKeys = <String, String>{};
  final _random = Random.secure();

  Future<void> load() async {
    loading = true;
    loadError = null;
    notifyListeners();
    try {
      products = await api.products();
    } on ApiException catch (e) {
      loadError = e.message; // Keep showing the last list we had.
    }
    loading = false;
    notifyListeners();
  }

  /// Returns the message to show the user.
  Future<String> buy(Product product) async {
    buying = product.id;
    notifyListeners();
    final key = _pendingKeys[product.id] ??=
        '${DateTime.now().microsecondsSinceEpoch}-${_random.nextInt(1000000000)}';
    try {
      await api.order(product.id, key);
      _pendingKeys.remove(product.id);
      return 'Ordered ${product.name}';
    } on ApiException catch (e) {
      // Retryable: keep the key, so tapping again cannot charge twice.
      if (!e.retryable) _pendingKeys.remove(product.id);
      return e.message;
    } finally {
      buying = null;
      notifyListeners();
    }
  }
}
