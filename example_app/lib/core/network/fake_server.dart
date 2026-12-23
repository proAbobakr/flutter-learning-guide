import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A tiny in-app REST backend for `/tasks`, so the app runs with no server.
///
/// It plugs in where OkHttp's MockWebServer would: below the HTTP client, so
/// the rest of the network layer behaves as it would against a real API.
class FakeServer implements HttpClientAdapter {
  FakeServer(this._prefs, {this.latency = const Duration(milliseconds: 400)});

  static const _key = 'fake_server_tasks';

  final SharedPreferences _prefs;
  final Duration latency;
  bool offline = false;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    await Future<void>.delayed(latency);
    if (offline) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'Offline mode',
      );
    }

    final tasks = _load();
    final segments = options.uri.pathSegments;
    if (segments.isEmpty || segments.first != 'tasks') return _json(null, 404);

    if (segments.length == 1) {
      switch (options.method) {
        case 'GET':
          return _json(tasks, 200);
        case 'POST':
          final nextId = tasks.fold<int>(
            1,
            (next, t) => (t['id'] as int) >= next ? (t['id'] as int) + 1 : next,
          );
          final created = {..._body(options), 'id': nextId};
          await _save([created, ...tasks]);
          return _json(created, 201);
      }
    } else {
      final id = int.tryParse(segments[1]);
      final index = tasks.indexWhere((t) => t['id'] == id);
      if (index < 0) return _json(null, 404);
      switch (options.method) {
        case 'PUT':
          tasks[index] = {..._body(options), 'id': id};
          await _save(tasks);
          return _json(tasks[index], 200);
        case 'DELETE':
          tasks.removeAt(index);
          await _save(tasks);
          return _json(null, 200);
      }
    }
    return _json(null, 405);
  }

  Map<String, dynamic> _body(RequestOptions options) =>
      Map<String, dynamic>.from(options.data as Map);

  List<Map<String, dynamic>> _load() {
    final saved = _prefs.getString(_key);
    if (saved == null) return _seed();
    return (jsonDecode(saved) as List).cast<Map<String, dynamic>>();
  }

  Future<void> _save(List<Map<String, dynamic>> tasks) =>
      _prefs.setString(_key, jsonEncode(tasks));

  ResponseBody _json(Object? body, int status) => ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  List<Map<String, dynamic>> _seed() => [
    {
      'id': 1,
      'title': 'Read about widgets',
      'notes': 'Everything on screen is a widget, like composables in Compose.',
      'done': true,
    },
    {
      'id': 2,
      'title': 'Try the State Lab tab',
      'notes': 'The same counter built four ways.',
      'done': false,
    },
    {
      'id': 3,
      'title': 'Go offline in Settings',
      'notes': 'Then pull to refresh and watch the error state.',
      'done': false,
    },
  ];

  @override
  void close({bool force = false}) {}
}
