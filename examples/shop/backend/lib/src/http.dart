/// A very small HTTP layer on dart:io, so the project needs no packages.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'contracts.dart';

typedef Handler = Future<Object?> Function(String method, List<String> path,
    Map<String, dynamic> body, HttpHeaders headers);

Future<HttpServer> serve(String name, int port, Handler handler) async {
  final server = await HttpServer.bind(InternetAddress.anyIPv4, port);
  server.listen((request) async {
    final response = request.response;
    // Lets the Flutter web build call us. Restrict the origin in production.
    response.headers
      ..set('Access-Control-Allow-Origin', '*')
      ..set('Access-Control-Allow-Headers', 'Content-Type, Idempotency-Key')
      ..set('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
    var status = 200;
    Object? result;
    try {
      if (request.method != 'OPTIONS') {
        final text = await utf8.decodeStream(request);
        final body = text.isEmpty ? <String, dynamic>{} : jsonDecode(text);
        if (body is! Map<String, dynamic>) {
          throw ShopException(400, 'Body must be a JSON object');
        }
        result = await handler(
            request.method, request.uri.pathSegments, body, request.headers);
      }
    } on ShopException catch (e) {
      status = e.status;
      result = {'error': e.message};
    } on FormatException {
      status = 400;
      result = {'error': 'Invalid JSON'};
    } catch (e, stack) {
      status = 500;
      result = {'error': 'Internal error'};
      print('$name: $e\n$stack');
    }
    response
      ..statusCode = status
      ..headers.contentType = ContentType.json
      ..write(jsonEncode(result));
    await response.close();
    print('$name ${request.method} ${request.uri.path} -> $status');
  });
  return server;
}

/// Calls another service. Every network call gets a timeout.
class ServiceClient {
  ServiceClient(this.name, this.baseUrl,
      {this.timeout = const Duration(seconds: 2)});

  final String name;
  final String baseUrl;
  final Duration timeout;
  final _client = HttpClient();

  Future<(int, Object?)> send(String method, String path,
      {Object? body, Map<String, String> headers = const {}}) async {
    try {
      return await () async {
        final request =
            await _client.openUrl(method, Uri.parse('$baseUrl$path'));
        headers.forEach(request.headers.set);
        if (body != null) {
          request.headers.contentType = ContentType.json;
          request.write(jsonEncode(body));
        }
        final response = await request.close();
        final text = await utf8.decodeStream(response);
        return (response.statusCode, jsonDecode(text) as Object?);
      }()
          .timeout(timeout);
    } on Exception {
      // Refused, reset, timed out or garbled: all mean "not available".
      throw ShopException(503, '$name is unavailable');
    }
  }

  /// Like [send], but turns error statuses into [ShopException].
  Future<Object?> call(String method, String path, {Object? body}) async {
    final (status, json) = await send(method, path, body: body);
    if (status >= 400) {
      throw ShopException(status, (json as Map)['error'] as String);
    }
    return json;
  }

  void close() => _client.close(force: true);
}
