import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shop_app/api.dart';
import 'package:shop_app/main.dart';
import 'package:shop_app/shop_model.dart';

const products = '[{"id":"keyboard","name":"Keyboard","priceCents":8900}]';

void main() {
  testWidgets('a retry reuses the key; a new purchase gets a new one', (
    tester,
  ) async {
    final keys = <String>[];
    var down = true;
    final client = MockClient((request) async {
      if (request.method == 'GET') return http.Response(products, 200);
      keys.add(request.headers['Idempotency-Key']!);
      return down
          ? http.Response(
              jsonEncode({'error': 'Payment service is unavailable'}),
              503,
            )
          : http.Response('{"id":"order-1"}', 200);
    });
    final model = ShopModel(ShopApi('http://test', client: client));
    await model.load();
    await tester.pumpWidget(ShopApp(model: model));

    await tester.tap(find.text('Buy'));
    await tester.pumpAndSettle();
    expect(find.text('Payment service is unavailable'), findsOneWidget);

    down = false;
    await tester.tap(find.text('Buy'));
    await tester.pumpAndSettle();
    expect(find.text('Ordered Keyboard'), findsOneWidget);

    await tester.tap(find.text('Buy'));
    await tester.pumpAndSettle();
    expect(keys[1], keys[0]);
    expect(keys[2], isNot(keys[0]));
  });

  testWidgets('shows an error when the shop is unreachable', (tester) async {
    final client = MockClient((_) async => throw http.ClientException('down'));
    final model = ShopModel(ShopApi('http://test', client: client));
    await model.load();
    await tester.pumpWidget(ShopApp(model: model));
    expect(find.textContaining('Cannot reach the shop'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });
}
