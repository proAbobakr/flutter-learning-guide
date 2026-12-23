import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'api.dart';
import 'shop_model.dart';

const _configuredUrl = String.fromEnvironment('API_URL');

/// The Android emulator reaches your computer at 10.0.2.2, not localhost.
String get apiUrl {
  if (_configuredUrl.isNotEmpty) return _configuredUrl;
  final android = !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  return android ? 'http://10.0.2.2:8080' : 'http://localhost:8080';
}

void main() => runApp(ShopApp(model: ShopModel(ShopApi(apiUrl))..load()));

class ShopApp extends StatelessWidget {
  const ShopApp({super.key, required this.model});
  final ShopModel model;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Shop',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorSchemeSeed: const Color(0xFF0F6E6A)),
    home: ShopScreen(model: model),
  );
}

class ShopScreen extends StatelessWidget {
  const ShopScreen({super.key, required this.model});
  final ShopModel model;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shop'),
        actions: [
          IconButton(
            tooltip: 'Reload',
            onPressed: model.load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: model,
        builder: (context, _) => Column(
          children: [
            if (model.loading) const LinearProgressIndicator(),
            if (model.loadError case final error?)
              MaterialBanner(
                content: Text(error),
                actions: [
                  TextButton(onPressed: model.load, child: const Text('Retry')),
                ],
              ),
            Expanded(
              child: ListView(
                children: [
                  for (final product in model.products)
                    ListTile(
                      title: Text(product.name),
                      subtitle: Text(money(product.priceCents)),
                      trailing: FilledButton(
                        onPressed: model.buying == null
                            ? () => _buy(context, product)
                            : null,
                        child: Text(
                          model.buying == product.id ? 'Buying…' : 'Buy',
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _buy(BuildContext context, Product product) async {
    final messenger = ScaffoldMessenger.of(context);
    final message = await model.buy(product);
    messenger
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
