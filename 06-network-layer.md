# Section 6: Network Layer

## Introduction

Building a robust network layer is crucial for any app. This section covers HTTP clients, REST API integration, serialization, error handling, and best practices.

## HTTP Client Options

### 1. http Package (Basic)

**Android Equivalent:** HttpURLConnection

```yaml
dependencies:
  http: ^1.7.0
```

```dart
import 'package:http/http.dart' as http;
import 'dart:convert';

class ApiService {
  static const String baseUrl = 'https://api.example.com';

  Future<User> getUser(int id) async {
    final response = await http.get(
      Uri.parse('$baseUrl/users/$id'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      return User.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to load user');
    }
  }

  Future<User> createUser(User user) async {
    final response = await http.post(
      Uri.parse('$baseUrl/users'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(user.toJson()),
    );

    if (response.statusCode == 201) {
      return User.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to create user');
    }
  }
}
```

### 2. Dio Package (Recommended)

**Android Equivalent:** Retrofit + OkHttp

```yaml
dependencies:
  dio: ^5.11.1
```

## Complete Network Layer Architecture

### Project Structure

```
lib/
├── data/
│   ├── models/
│   │   └── models.dart
│   ├── api/
│   │   ├── api_client.dart
│   │   ├── api_endpoints.dart
│   │   ├── api_interceptors.dart
│   │   └── api_error.dart
│   └── repositories/
│       └── user_repository.dart
```

### Step 1: Define Models

```dart
// data/models/models.dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'models.freezed.dart';
part 'models.g.dart';

@freezed
abstract class Profile with _$Profile {
  const factory Profile({
    required int id,
    required String name,
    required String email,
    @JsonKey(name: 'phone_number') String? phoneNumber,
    @JsonKey(name: 'created_at') DateTime? createdAt,
  }) = _Profile;

  factory Profile.fromJson(Map<String, dynamic> json) =>
      _$ProfileFromJson(json);
}

@Freezed(genericArgumentFactories: true)
abstract class ApiResponse<T> with _$ApiResponse<T> {
  const factory ApiResponse({
    required bool success,
    String? message,
    T? data,
    @JsonKey(name: 'error_code') String? errorCode,
  }) = _ApiResponse<T>;

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Object? json) fromJsonT,
  ) => _$ApiResponseFromJson(json, fromJsonT);
}
```

The rest of this section uses `Profile` as the user model.

### Step 2: API Endpoints

```dart
// data/api/api_endpoints.dart
class ApiEndpoints {
  static const String baseUrl = 'https://api.example.com/v1';

  // Auth
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String logout = '/auth/logout';

  // Users
  static const String users = '/users';
  static String userById(int id) => '/users/$id';
  static String userPosts(int id) => '/users/$id/posts';

  // Posts
  static const String posts = '/posts';
  static String postById(int id) => '/posts/$id';
}
```

### Step 3: Custom Exceptions

```dart
// data/api/api_error.dart
/// Sealed, so a `switch` over it must handle every case.
sealed class ApiError implements Exception {
  const ApiError(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

final class NetworkError extends ApiError {
  const NetworkError() : super('No internet connection');
}

final class TimeoutError extends ApiError {
  const TimeoutError() : super('Request timeout');
}

final class UnauthorizedError extends ApiError {
  const UnauthorizedError() : super('Unauthorized', statusCode: 401);
}

final class ServerError extends ApiError {
  const ServerError(super.message, {super.statusCode});
}
```

### Step 4: Interceptors

```dart
// data/api/api_interceptors.dart
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

abstract interface class TokenManager {
  Future<String?> getToken();
  Future<String?> refreshToken();
  Future<void> clearToken();
}

/// QueuedInterceptor handles one request at a time, so ten failing calls
/// don't start ten token refreshes (like OkHttp's synchronized Authenticator).
class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor(this._tokens, this._retryClient);

  final TokenManager _tokens;
  final Dio _retryClient; // A Dio without this interceptor

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _tokens.getToken();
    if (token != null) options.headers['Authorization'] = 'Bearer $token';
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode != 401) return handler.next(err);
    try {
      final token = await _tokens.refreshToken();
      if (token == null) return handler.next(err);
      err.requestOptions.headers['Authorization'] = 'Bearer $token';
      handler.resolve(await _retryClient.fetch(err.requestOptions));
    } catch (_) {
      await _tokens.clearToken(); // Then send the user to login
      handler.next(err);
    }
  }
}

class RetryInterceptor extends Interceptor {
  RetryInterceptor(
    this._dio, {
    this.maxRetries = 3,
    this.retryDelay = const Duration(seconds: 1),
  });

  final Dio _dio;
  final int maxRetries;
  final Duration retryDelay;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final extra = err.requestOptions.extra;
    final retries = extra['retries'] as int? ?? 0;
    if (retries >= maxRetries || !_shouldRetry(err)) return handler.next(err);

    extra['retries'] = retries + 1;
    await Future<void>.delayed(retryDelay * (retries + 1));
    try {
      handler.resolve(await _dio.fetch(err.requestOptions));
    } on DioException catch (e) {
      handler.next(e);
    }
  }

  // Only retry GET: repeating a POST could create the same thing twice.
  bool _shouldRetry(DioException err) =>
      err.requestOptions.method == 'GET' &&
      (err.type == DioExceptionType.connectionTimeout ||
          err.type == DioExceptionType.receiveTimeout ||
          (err.response?.statusCode ?? 0) >= 500);
}

/// Dio ships a logger. Add it last, and only in debug builds.
void addLogging(Dio dio) {
  if (kDebugMode) {
    dio.interceptors.add(LogInterceptor(requestBody: true, responseBody: true));
  }
}
```

### Step 5: API Client

```dart
// data/api/api_client.dart
import 'package:dio/dio.dart';

import 'api_error.dart';
import 'api_interceptors.dart';

class ApiClient {
  ApiClient({required String baseUrl, required TokenManager tokenManager}) {
    final options = BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {'Accept': 'application/json'},
    );
    _dio = Dio(options);
    _dio.interceptors.addAll([
      AuthInterceptor(tokenManager, Dio(options)),
      RetryInterceptor(_dio),
    ]);
    addLogging(_dio);
  }

  late final Dio _dio;

  Future<T> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    required T Function(dynamic json) fromJson,
  }) => _send(
    () => _dio.get<dynamic>(path, queryParameters: queryParameters),
    fromJson,
  );

  Future<T> post<T>(
    String path, {
    Object? data,
    required T Function(dynamic json) fromJson,
  }) => _send(() => _dio.post<dynamic>(path, data: data), fromJson);

  Future<T> put<T>(
    String path, {
    Object? data,
    required T Function(dynamic json) fromJson,
  }) => _send(() => _dio.put<dynamic>(path, data: data), fromJson);

  Future<void> delete(String path) =>
      _send(() => _dio.delete<dynamic>(path), (_) {});

  Future<T> uploadFile<T>(
    String path, {
    required String filePath,
    required String fileKey,
    ProgressCallback? onSendProgress,
    required T Function(dynamic json) fromJson,
  }) async {
    final formData = FormData.fromMap({
      fileKey: await MultipartFile.fromFile(filePath),
    });
    return _send(
      () => _dio.post<dynamic>(
        path,
        data: formData,
        onSendProgress: onSendProgress,
      ),
      fromJson,
    );
  }

  Future<T> _send<T>(
    Future<Response<dynamic>> Function() request,
    T Function(dynamic json) fromJson,
  ) async {
    try {
      return fromJson((await request()).data);
    } on DioException catch (e) {
      throw _toApiError(e);
    }
  }

  ApiError _toApiError(DioException e) => switch (e.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout => const TimeoutError(),
    DioExceptionType.connectionError => const NetworkError(),
    _ when e.response?.statusCode == 401 => const UnauthorizedError(),
    _ => ServerError(
      switch (e.response?.data) {
        {'message': final String message} => message,
        _ => e.message ?? 'Unknown error',
      },
      statusCode: e.response?.statusCode,
    ),
  };
}
```

### Step 6: Repository

```dart
// data/repositories/user_repository.dart
import '../models/models.dart';
import '../api/api_client.dart';
import '../api/api_endpoints.dart';

class UserRepository {
  UserRepository(this._api);

  final ApiClient _api;

  Profile _user(dynamic json) => Profile.fromJson(json as Map<String, dynamic>);

  Future<List<Profile>> getUsers({int page = 1, int limit = 20}) => _api.get(
    ApiEndpoints.users,
    queryParameters: {'page': page, 'limit': limit},
    fromJson: (json) => (json as List).map(_user).toList(),
  );

  Future<Profile> getUserById(int id) =>
      _api.get(ApiEndpoints.userById(id), fromJson: _user);

  Future<Profile> createUser(Profile user) =>
      _api.post(ApiEndpoints.users, data: user.toJson(), fromJson: _user);

  Future<Profile> updateUser(Profile user) =>
      _api.put(ApiEndpoints.userById(user.id), data: user.toJson(), fromJson: _user);

  Future<void> deleteUser(int id) => _api.delete(ApiEndpoints.userById(id));
}
```

## Using Retrofit (Type-safe API)

**Android Equivalent:** Retrofit

```yaml
dependencies:
  dio: ^5.11.1
  retrofit: ^4.10.0
  json_annotation: ^4.12.0

dev_dependencies:
  retrofit_generator: ^10.3.0
  build_runner: ^2.16.0
  json_serializable: ^6.15.0
```

```dart
// data/api/api_service.dart
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/models.dart';

part 'api_service.g.dart';

@RestApi(baseUrl: 'https://api.example.com/v1')
abstract class ApiService {
  factory ApiService(Dio dio, {String? baseUrl}) = _ApiService;

  @GET('/users')
  Future<List<Profile>> getUsers(
    @Query('page') int page,
    @Query('limit') int limit,
  );

  @GET('/users/{id}')
  Future<Profile> getUserById(@Path('id') int id);

  @POST('/users')
  Future<Profile> createUser(@Body() Profile user);

  @PUT('/users/{id}')
  Future<Profile> updateUser(@Path('id') int id, @Body() Profile user);

  @DELETE('/users/{id}')
  Future<void> deleteUser(@Path('id') int id);

  @POST('/users/{id}/avatar')
  @MultiPart()
  Future<Profile> uploadAvatar(
    @Path('id') int id,
    @Part(name: 'avatar') File file,
  );

  @GET('/users/search')
  Future<List<Profile>> searchUsers(
    @Query('q') String query,
    @Queries() Map<String, dynamic> filters,
  );
}

// Generate code
// dart run build_runner build
```

## Comparison with Android

### Android (Retrofit + Coroutines)

```kotlin
interface ApiService {
    @GET("users/{id}")
    suspend fun getUser(@Path("id") id: Int): Response<User>

    @POST("users")
    suspend fun createUser(@Body user: User): Response<User>
}

class UserRepository(private val apiService: ApiService) {
    suspend fun getUser(id: Int): Result<User> {
        return try {
            val response = apiService.getUser(id)
            if (response.isSuccessful) {
                Result.success(response.body()!!)
            } else {
                Result.failure(Exception(response.message()))
            }
        } catch (e: Exception) {
            Result.failure(e)
        }
    }
}
```

### Flutter (Dio + Future)

```dart
class ApiService {
  final Dio dio;

  ApiService(this.dio);

  Future<User> getUser(int id) async {
    final response = await dio.get('/users/$id');
    return User.fromJson(response.data);
  }

  Future<User> createUser(User user) async {
    final response = await dio.post('/users', data: user.toJson());
    return User.fromJson(response.data);
  }
}

class UserRepository {
  final ApiService _apiService;

  UserRepository(this._apiService);

  Future<User> getUser(int id) async {
    try {
      return await _apiService.getUser(id);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }
}
```

## Error Handling Patterns

### Pattern 1: Result/Either Pattern

```dart
// Define the Result type and use it
import '../models/models.dart';
import 'api_error.dart';
import '../repositories/user_repository.dart';

sealed class Result<T> {
  const Result();
}

final class Success<T> extends Result<T> {
  const Success(this.data);
  final T data;
}

final class Failure<T> extends Result<T> {
  const Failure(this.error);
  final ApiError error;
}

extension SafeUserCalls on UserRepository {
  Future<Result<Profile>> findUser(int id) async {
    try {
      return Success(await getUserById(id));
    } on ApiError catch (e) {
      return Failure(e);
    }
  }
}

// In a ViewModel
Future<String> describe(UserRepository repository) async {
  return switch (await repository.findUser(1)) {
    Success(:final data) => data.name,
    Failure(error: NetworkError()) => 'You are offline',
    Failure(:final error) => error.message,
  };
}
```

### Pattern 2: Try-Catch in ViewModel

```dart
Future<void> loadUser(int id) async {
  try {
    setState(() => isLoading = true);
    final user = await _repository.getUser(id);
    setState(() {
      this.user = user;
      isLoading = false;
    });
  } on UnauthorizedError {
    // Handle unauthorized
    _navigateToLogin();
  } on NetworkError {
    // Handle network error
    _showError('No internet connection');
  } on ApiError catch (e) {
    // Handle API error
    _showError(e.message);
  } finally {
    setState(() => isLoading = false);
  }
}
```

## Testing the Network Layer

```yaml
dev_dependencies:
  mocktail: ^1.0.5
```

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:my_app/data/models/models.dart';
import 'package:my_app/data/api/api_client.dart';
import 'package:my_app/data/api/api_error.dart';
import 'package:my_app/data/repositories/user_repository.dart';

// mocktail works like MockK and needs no code generation.
class MockApiClient extends Mock implements ApiClient {}

void main() {
  late MockApiClient api;
  late UserRepository repository;

  setUp(() {
    api = MockApiClient();
    repository = UserRepository(api);
  });

  test('getUserById returns the user', () async {
    const user = Profile(id: 1, name: 'John', email: 'john@example.com');
    when(
      () => api.get<Profile>('/users/1', fromJson: any(named: 'fromJson')),
    ).thenAnswer((_) async => user);

    expect(await repository.getUserById(1), user);
  });

  test('getUserById passes errors on', () {
    when(
      () => api.get<Profile>('/users/1', fromJson: any(named: 'fromJson')),
    ).thenAnswer((_) async => throw const NetworkError());

    expect(repository.getUserById(1), throwsA(isA<NetworkError>()));
  });
}
```

## Best Practices

1. **Use a single Dio instance** - Create it once and reuse
2. **Implement proper error handling** - Use custom exceptions
3. **Add interceptors** - For auth, logging, retry
4. **Use models** - Don't work with raw JSON
5. **Repository pattern** - Separate API calls from business logic
6. **Timeout configuration** - Set reasonable timeouts
7. **Cancel requests** - Use CancelToken for long operations
8. **Cache responses** - Use dio_cache_interceptor package
9. **Test thoroughly** - Mock API calls in tests
10. **Environment configuration** - Different URLs for dev/staging/prod

## Next Steps

Now that you understand networking, let's explore state management approaches in [Section 7: State Management](./07-state-management.md).
