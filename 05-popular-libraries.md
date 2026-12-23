# Section 5: Popular Libraries & Packages

## Introduction

Flutter's package ecosystem is hosted on [pub.dev](https://pub.dev), similar to Maven Central for Android. This section covers the most essential and popular packages you'll need.

## Package Management

### Adding Dependencies

**Android (build.gradle):**
```gradle
dependencies {
    implementation 'com.squareup.retrofit2:retrofit:2.9.0'
    implementation 'org.jetbrains.kotlinx:kotlinx-coroutines-android:1.6.4'
}
```

**Flutter (pubspec.yaml):**
```yaml
dependencies:
  dio: ^5.11.1
  provider: ^6.1.6

dev_dependencies:
  build_runner: ^2.16.0
```

Then run:
```bash
flutter pub get  # Similar to Gradle sync
```

## Essential Packages by Category

### 1. State Management

| Package | Android Equivalent | Use Case |
|---------|-------------------|----------|
| provider | ViewModel + LiveData | Simple, recommended by Flutter team |
| flutter_riverpod | Hilt + ViewModel | Compile-safe DI and async state |
| flutter_bloc | MVI | Complex state, predictable patterns |
| get | - | Simple, includes navigation |
| mobx | MobX Android | Reactive state management |

#### Provider (Recommended for beginners)

```yaml
dependencies:
  provider: ^6.1.1
```

```dart
// 1. Create a ChangeNotifier (similar to ViewModel)
class CounterProvider extends ChangeNotifier {
  int _count = 0;

  int get count => _count;

  void increment() {
    _count++;
    notifyListeners();  // Similar to LiveData.postValue()
  }
}

// 2. Provide it
void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => CounterProvider(),
      child: MyApp(),
    ),
  );
}

// 3. Consume it
class CounterScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final counter = context.watch<CounterProvider>();

    return Column(
      children: [
        Text('Count: ${counter.count}'),
        ElevatedButton(
          onPressed: counter.increment,
          child: Text('Increment'),
        ),
      ],
    );
  }
}
```

#### Riverpod (Modern alternative)

```yaml
dependencies:
  flutter_riverpod: ^3.5.0
```

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

// 1. A Notifier holds the state (like a ViewModel)
class CounterNotifier extends Notifier<int> {
  @override
  int build() => 0; // Initial state

  void increment() => state++;
  void decrement() => state--;
  void reset() => state = 0;
}

final counterProvider = NotifierProvider<CounterNotifier, int>(
  CounterNotifier.new,
);

// 2. Wrap the app with ProviderScope
void main() {
  runApp(const ProviderScope(child: MaterialApp(home: CounterScreen())));
}

// 3. Consume with ConsumerWidget
class CounterScreen extends ConsumerWidget {
  const CounterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(counterProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Counter')),
      body: Center(child: Text('Count: $count')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => ref.read(counterProvider.notifier).increment(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
```

### 2. Networking

| Package | Android Equivalent | Description |
|---------|-------------------|-------------|
| dio | Retrofit + OkHttp | HTTP client with interceptors |
| http | HttpURLConnection | Simple HTTP requests |
| retrofit | Retrofit | Type-safe HTTP client (code generation) |

#### Dio (Most popular)

```yaml
dependencies:
  dio: ^5.4.0
```

```dart
class ApiService {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'https://api.example.com',
      connectTimeout: Duration(seconds: 5),
      receiveTimeout: Duration(seconds: 3),
    ),
  );

  ApiService() {
    // Add interceptors
    _dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        // Add auth token
        options.headers['Authorization'] = 'Bearer $token';
        return handler.next(options);
      },
      onError: (error, handler) {
        // Handle errors
        return handler.next(error);
      },
    ));
  }

  Future<User> getUser(int id) async {
    try {
      final response = await _dio.get('/users/$id');
      return User.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<User>> getUsers() async {
    final response = await _dio.get('/users');
    return (response.data as List)
        .map((json) => User.fromJson(json))
        .toList();
  }

  Future<User> createUser(User user) async {
    final response = await _dio.post('/users', data: user.toJson());
    return User.fromJson(response.data);
  }
}
```

### 3. JSON Serialization

| Package | Android Equivalent | Description |
|---------|-------------------|-------------|
| json_serializable | Gson / Moshi | Code generation for JSON |
| freezed | Kotlin data and sealed classes | Immutable data classes |
| built_value | AutoValue | Immutable value types |

#### json_serializable

```yaml
dependencies:
  json_annotation: ^4.12.0

dev_dependencies:
  build_runner: ^2.16.0
  json_serializable: ^6.15.0
```

```dart
import 'package:json_annotation/json_annotation.dart';

part 'user.g.dart';

@JsonSerializable()
class User {
  const User({required this.id, required this.name, required this.email});

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);

  final int id;
  final String name;

  @JsonKey(name: 'email_address') // Custom JSON key
  final String email;

  Map<String, dynamic> toJson() => _$UserToJson(this);
}
```

Run code generation:
```bash
dart run build_runner build
# Or watch for changes
dart run build_runner watch
```

#### Freezed (Recommended for data classes)

```yaml
dependencies:
  freezed_annotation: ^3.1.0

dev_dependencies:
  build_runner: ^2.16.0
  freezed: ^4.0.3
  json_serializable: ^6.15.0
```

```dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'user.freezed.dart';
part 'user.g.dart';

@freezed
abstract class User with _$User {
  const factory User({
    required int id,
    required String name,
    String? email,
  }) = _User;

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
}

// Provides: copyWith, ==, hashCode, toString, fromJson, toJson
```

### 4. Local Storage

| Package | Android Equivalent | Use Case |
|---------|-------------------|----------|
| shared_preferences | DataStore | Simple key-value storage |
| hive_ce | - | Key-value object boxes |
| sqflite | SQLiteOpenHelper | SQLite database |
| drift | Room | Typed, reactive SQLite |

> The original `hive` (last release 2022) and `isar` (2023) are no longer updated.
> Use `hive_ce`, the community continuation, or `drift`.

#### shared_preferences

```yaml
dependencies:
  shared_preferences: ^2.5.6
```

```dart
import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  static const _keyTheme = 'theme';

  // Like Jetpack DataStore: every call is async.
  final _prefs = SharedPreferencesAsync();

  Future<void> saveTheme(String theme) => _prefs.setString(_keyTheme, theme);

  Future<String?> getTheme() => _prefs.getString(_keyTheme);

  Future<void> clearAll() => _prefs.clear();
}
```

Don't keep auth tokens here. Use `flutter_secure_storage`.

#### hive_ce

```yaml
dependencies:
  hive_ce: ^2.26.2
  hive_ce_flutter: ^2.6.2

dev_dependencies:
  hive_ce_generator: ^1.12.0
  build_runner: ^2.16.0
```

```dart
import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:material_ui/material_ui.dart';

part 'hive.g.dart';

// One annotation lists the adapters to generate.
@GenerateAdapters([AdapterSpec<Contact>()])
class Contact {
  Contact({required this.id, required this.name, this.email});

  final int id;
  final String name;
  final String? email;
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(ContactAdapter());
  await Hive.openBox<Contact>('contacts');
  runApp(const MaterialApp(home: Placeholder()));
}

class ContactRepository {
  final Box<Contact> _box = Hive.box<Contact>('contacts');

  Future<void> add(Contact contact) => _box.put(contact.id, contact);
  Contact? get(int id) => _box.get(id);
  List<Contact> getAll() => _box.values.toList();
  Future<void> delete(int id) => _box.delete(id);
}
```

### 5. Dependency Injection

| Package | Android Equivalent | Description |
|---------|-------------------|-------------|
| get_it | Hilt/Dagger | Service locator |
| injectable | Hilt | Code generation for get_it |
| provider | Hilt (simpler) | DI via widget tree |

#### get_it + injectable

```yaml
dependencies:
  get_it: ^9.3.0
  injectable: ^3.0.0

dev_dependencies:
  injectable_generator: ^3.1.0
  build_runner: ^2.16.0
```

```dart
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:material_ui/material_ui.dart';

import 'injection.config.dart';

// 1. Setup
final getIt = GetIt.instance;

@InjectableInit()
void configureDependencies() => getIt.init();

// 2. Define dependencies
@module
abstract class NetworkModule {
  // Like a Hilt @Module for types you don't own
  @singleton
  Dio dio() => Dio(BaseOptions(baseUrl: 'https://api.example.com'));
}

@singleton
class UserService {
  UserService(this.dio);
  final Dio dio;
}

@injectable
class UserViewModel {
  UserViewModel(this.service);
  final UserService service;
}

// 3. Initialize in main
void main() {
  configureDependencies();
  runApp(MaterialApp(home: UserScreen()));
}

// 4. Use
class UserScreen extends StatelessWidget {
  UserScreen({super.key});

  final viewModel = getIt<UserViewModel>();

  @override
  Widget build(BuildContext context) => const Placeholder();
}
```

### 6. Navigation

| Package | Android Equivalent | Description |
|---------|-------------------|-------------|
| go_router | Navigation Component | Declarative routing |
| auto_route | Navigation Component | Code generation routing |

#### go_router

```yaml
dependencies:
  go_router: ^18.2.1
```

```dart
final router = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => HomeScreen(),
    ),
    GoRoute(
      path: '/user/:id',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return UserScreen(userId: int.parse(id));
      },
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => SettingsScreen(),
    ),
  ],
);

void main() {
  runApp(MaterialApp.router(
    routerConfig: router,
  ));
}

// Navigate
context.go('/user/123');
context.push('/settings');
context.pop();
```

### 7. Image Loading & Caching

| Package | Android Equivalent | Description |
|---------|-------------------|-------------|
| cached_network_image | Glide / Picasso | Image caching |
| flutter_cache_manager | - | General file caching |

```yaml
dependencies:
  cached_network_image: ^4.1.2
```

```dart
CachedNetworkImage(
  imageUrl: 'https://example.com/image.jpg',
  placeholder: (context, url) => CircularProgressIndicator(),
  errorWidget: (context, url, error) => Icon(Icons.error),
  fit: BoxFit.cover,
)
```

### 8. Database (SQL)

```yaml
dependencies:
  sqflite: ^2.4.8
  path: ^1.9.1
```

```dart
class DatabaseService {
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'app_database.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE users (
            id INTEGER PRIMARY KEY,
            name TEXT NOT NULL,
            email TEXT
          )
        ''');
      },
    );
  }

  Future<int> insertUser(User user) async {
    final db = await database;
    return await db.insert('users', user.toMap());
  }

  Future<List<User>> getUsers() async {
    final db = await database;
    final maps = await db.query('users');
    return maps.map((map) => User.fromMap(map)).toList();
  }

  Future<int> updateUser(User user) async {
    final db = await database;
    return await db.update(
      'users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  Future<int> deleteUser(int id) async {
    final db = await database;
    return await db.delete(
      'users',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
```

### 9. Testing

```yaml
dev_dependencies:
  flutter_test:
    sdk: flutter
  mocktail: ^1.0.5
  bloc_test: ^10.0.2
  integration_test:
    sdk: flutter
```

```dart
// Unit test
void main() {
  group('Counter', () {
    test('starts at 0', () {
      final counter = Counter();
      expect(counter.value, 0);
    });

    test('increments', () {
      final counter = Counter();
      counter.increment();
      expect(counter.value, 1);
    });
  });
}

// Widget test
void main() {
  testWidgets('Counter increments smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(MyApp());

    expect(find.text('0'), findsOneWidget);
    expect(find.text('1'), findsNothing);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();

    expect(find.text('0'), findsNothing);
    expect(find.text('1'), findsOneWidget);
  });
}
```

### 10. Utilities

#### intl (Internationalization)

```yaml
dependencies:
  intl: ^0.20.3
```

```dart
// Date formatting
import 'package:intl/intl.dart';

final formatter = DateFormat('yyyy-MM-dd');
final dateString = formatter.format(DateTime.now());

// Number formatting
final currencyFormatter = NumberFormat.currency(symbol: '\$');
final price = currencyFormatter.format(99.99);  // $99.99
```

#### logger

```yaml
dependencies:
  logger: ^2.8.0
```

```dart
final logger = Logger(
  printer: PrettyPrinter(),
);

logger.d('Debug message');
logger.i('Info message');
logger.w('Warning message');
logger.e('Error message');
```

#### equatable (Easy equality)

```yaml
dependencies:
  equatable: ^3.0.0
```

```dart
class User extends Equatable {
  final int id;
  final String name;

  const User(this.id, this.name);

  @override
  List<Object?> get props => [id, name];
}

// Now you get == and hashCode for free
final user1 = User(1, 'John');
final user2 = User(1, 'John');
print(user1 == user2);  // true
```

### 11. Async & Reactive

#### rxdart (RxJava equivalent)

```yaml
dependencies:
  rxdart: ^0.28.0
```

```dart
// BehaviorSubject (similar to LiveData)
final _counterSubject = BehaviorSubject<int>.seeded(0);

Stream<int> get counterStream => _counterSubject.stream;
int get currentValue => _counterSubject.value;

void increment() {
  _counterSubject.add(_counterSubject.value + 1);
}

void dispose() {
  _counterSubject.close();
}

// Operators
stream
  .debounceTime(Duration(milliseconds: 500))
  .distinctUntilChanged()
  .listen((value) {
    print(value);
  });
```

### 12. Platform Integration

```yaml
dependencies:
  url_launcher: ^6.3.3  # Open URLs, make calls
  image_picker: ^1.2.4  # Pick images from gallery/camera
  path_provider: ^2.1.7  # Get app directories
  permission_handler: ^13.1.1  # Handle permissions
  device_info_plus: ^13.3.0  # Device information
  package_info_plus: ^10.2.2  # App information

```

### 13. UI Enhancement

```yaml
dependencies:
  shimmer: ^4.0.0  # Loading skeleton
  lottie: ^3.8.2  # Lottie animations
  flutter_svg: ^2.6.0  # SVG support
  google_fonts: ^9.0.0  # Google Fonts
```

```dart
// Shimmer
Shimmer.fromColors(
  baseColor: Colors.grey[300]!,
  highlightColor: Colors.grey[100]!,
  child: Container(width: 200, height: 100),
)

// Lottie
Lottie.asset('assets/animations/loading.json')

// Google Fonts
Text(
  'Hello',
  style: GoogleFonts.roboto(fontSize: 24),
)
```

## Recommended Package Combinations

All of these also need `material_ui`.

### Minimal App (Simple)
```yaml
dependencies:
  flutter:
    sdk: flutter
  material_ui: ^1.1.0
  provider: ^6.1.6
  http: ^1.7.0
  shared_preferences: ^2.5.6
```

### Standard App (Recommended)
```yaml
dependencies:
  material_ui: ^1.1.0
  flutter_riverpod: ^3.5.0        # State and DI
  dio: ^5.11.1                    # Networking
  json_annotation: ^4.12.0        # Serialization
  freezed_annotation: ^3.1.0
  shared_preferences: ^2.5.6      # Storage
  go_router: ^18.2.1              # Navigation
  intl: ^0.20.3                   # Utilities

dev_dependencies:
  build_runner: ^2.16.0
  json_serializable: ^6.15.0
  freezed: ^4.0.3
  mocktail: ^1.0.5
```

### Enterprise App (Full-featured)
```yaml
dependencies:
  material_ui: ^1.1.0
  flutter_bloc: ^9.1.4            # Strict, traceable state
  get_it: ^9.3.0                  # DI
  injectable: ^3.0.0
  dio: ^5.11.1                    # Networking
  retrofit: ^4.10.0
  freezed_annotation: ^3.1.0      # Serialization
  drift: ^2.36.0                  # Database
  go_router: ^18.2.1              # Navigation

dev_dependencies:
  build_runner: ^2.16.0
  bloc_test: ^10.0.2
  mocktail: ^1.0.5
```

## Package Discovery

- **Official packages**: [pub.dev/publishers/flutter.dev](https://pub.dev/publishers/flutter.dev)
- **Most popular**: [pub.dev/packages?sort=popularity](https://pub.dev/packages?sort=popularity)
- **Search**: [pub.dev](https://pub.dev)
- **Awesome Flutter**: [GitHub - Awesome Flutter](https://github.com/Solido/awesome-flutter)

## Next Steps

Now that you know the essential packages, let's dive deep into networking in [Section 6: Network Layer](./06-network-layer.md).
