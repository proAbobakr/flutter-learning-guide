import 'package:shop_backend/shop.dart';

Future<void> main() async {
  await startMonolith(8080);
  print('Monolith on http://localhost:8080');
}
