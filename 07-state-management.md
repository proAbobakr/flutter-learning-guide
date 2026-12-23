# Section 7: State Management

## Introduction

State management is one of the most important topics in Flutter development. Coming from Android, you're familiar with concepts like ViewModel, LiveData, and StateFlow. Flutter offers multiple approaches, each with its own philosophy and use cases.

## Android State Management Review

**Android (MVVM with ViewModel):**
```kotlin
class UserViewModel : ViewModel() {
    private val _user = MutableLiveData<User>()
    val user: LiveData<User> = _user

    private val _isLoading = MutableLiveData<Boolean>()
    val isLoading: LiveData<Boolean> = _isLoading

    fun loadUser(id: Int) {
        viewModelScope.launch {
            _isLoading.value = true
            try {
                val user = repository.getUser(id)
                _user.value = user
            } catch (e: Exception) {
                // Handle error
            } finally {
                _isLoading.value = false
            }
        }
    }
}
```

## Flutter State Management Options

### 1. setState (Basic - Built-in)

**Use Case:** Simple, local widget state

**Android Equivalent:** View state (not ViewModel)

```dart
class CounterScreen extends StatefulWidget {
  @override
  State<CounterScreen> createState() => _CounterScreenState();
}

class _CounterScreenState extends State<CounterScreen> {
  int _counter = 0;
  bool _isLoading = false;

  void _incrementCounter() {
    setState(() {
      _counter++;
    });
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Fetch data
      await Future.delayed(Duration(seconds: 2));
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Counter')),
      body: Center(
        child: _isLoading
            ? CircularProgressIndicator()
            : Text('Count: $_counter'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _incrementCounter,
        child: Icon(Icons.add),
      ),
    );
  }
}
```

**Pros:**
- ✅ Simple and straightforward
- ✅ No external dependencies
- ✅ Good for simple, local state

**Cons:**
- ❌ State tied to widget
- ❌ Hard to share state
- ❌ No separation of concerns
- ❌ Hard to test

**When to use:** Simple counters, toggles, form fields within a single widget

---

## 2. Provider (Recommended by Flutter Team)

**Android Equivalent:** ViewModel + LiveData

```yaml
dependencies:
  provider: ^6.1.6
```

### Basic Example

```dart
// 1. Create ChangeNotifier (like ViewModel)
class CounterProvider extends ChangeNotifier {
  int _count = 0;

  int get count => _count;

  void increment() {
    _count++;
    notifyListeners();  // Like LiveData.postValue()
  }

  void decrement() {
    _count--;
    notifyListeners();
  }

  void reset() {
    _count = 0;
    notifyListeners();
  }
}

// 2. Provide it at app level
void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => CounterProvider(),
      child: MyApp(),
    ),
  );
}

// 3. Consume in widgets
class CounterScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Watch for changes (rebuilds on change)
    final counter = context.watch<CounterProvider>();

    return Scaffold(
      appBar: AppBar(title: Text('Counter')),
      body: Center(
        child: Text('Count: ${counter.count}'),
      ),
      floatingActionButton: FloatingActionButton(
        // Read without rebuilding
        onPressed: () => context.read<CounterProvider>().increment(),
        child: Icon(Icons.add),
      ),
    );
  }
}
```

### Advanced Example (Real-world)

```dart
// User Provider
class UserProvider extends ChangeNotifier {
  final UserRepository _repository;

  UserProvider(this._repository);

  User? _user;
  bool _isLoading = false;
  String? _error;

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadUser(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _user = await _repository.getUser(id);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void logout() {
    _user = null;
    notifyListeners();
  }
}

// Multiple providers
void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CounterProvider()),
        ChangeNotifierProvider(
          create: (_) => UserProvider(UserRepository()),
        ),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: MyApp(),
    ),
  );
}

// Consuming
class UserProfileScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();

    if (userProvider.isLoading) {
      return Center(child: CircularProgressIndicator());
    }

    if (userProvider.error != null) {
      return Center(child: Text('Error: ${userProvider.error}'));
    }

    final user = userProvider.user;
    if (user == null) {
      return Center(child: Text('No user'));
    }

    return Column(
      children: [
        Text('Name: ${user.name}'),
        Text('Email: ${user.email}'),
        ElevatedButton(
          onPressed: () => context.read<UserProvider>().logout(),
          child: Text('Logout'),
        ),
      ],
    );
  }
}
```

**Pros:**
- ✅ Recommended by Flutter team
- ✅ Simple API
- ✅ Good for small to medium apps
- ✅ Easy to learn
- ✅ Good ecosystem support

**Cons:**
- ❌ Boilerplate for complex states
- ❌ No built-in async state handling
- ❌ Can be verbose

**When to use:** Most apps, especially if you're new to Flutter

---

## 3. Riverpod (Modern Provider)

**Android Equivalent:** Hilt + ViewModel (more powerful)

```yaml
dependencies:
  flutter_riverpod: ^3.5.0
```

### Basic Example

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

### Advanced Example

`Profile` is the freezed model from [Section 6](./06-network-layer.md).

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'models.dart';
import 'user_repository.dart';

final userRepositoryProvider = Provider((ref) => UserRepository());

// AsyncNotifier covers loading, data and error for you.
class UserNotifier extends AsyncNotifier<Profile> {
  UserNotifier(this.userId); // A "family" argument arrives here

  final int userId;

  @override
  Future<Profile> build() =>
      ref.watch(userRepositoryProvider).getUser(userId);

  Future<void> rename(String name) async {
    final current = await future;
    state = await AsyncValue.guard(
      () => ref
          .read(userRepositoryProvider)
          .updateUser(current.copyWith(name: name)),
    );
  }
}

final userProvider = AsyncNotifierProvider.autoDispose
    .family<UserNotifier, Profile, int>(UserNotifier.new);

// One provider depending on another: re-runs when the user changes.
final userPostsProvider = FutureProvider.autoDispose.family<List<String>, int>((
  ref,
  userId,
) async {
  final user = await ref.watch(userProvider(userId).future);
  return ref.watch(userRepositoryProvider).getUserPosts(user.id);
});

class UserProfileScreen extends ConsumerWidget {
  const UserProfileScreen({super.key, required this.userId});

  final int userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userProvider(userId));

    return switch (user) {
      AsyncValue(:final value?) => Column(
        children: [Text('Name: ${value.name}'), Text('Email: ${value.email}')],
      ),
      AsyncValue(:final error?) => Center(child: Text('Error: $error')),
      _ => const Center(child: CircularProgressIndicator()),
    };
  }
}
```

**Pros:**
- ✅ Compile-time safety
- ✅ No BuildContext needed
- ✅ Better testing
- ✅ Automatic disposal
- ✅ Provider dependencies
- ✅ Family and autoDispose modifiers
- ✅ Built-in `AsyncValue` for loading and errors

> Riverpod 3 changed the API. `StateNotifierProvider`, which many tutorials still use, now
> lives in `package:flutter_riverpod/legacy.dart`. Failed providers are also retried
> automatically; pass `retry: (_, _) => null` to `ProviderScope` to turn that off.

**Cons:**
- ❌ Steeper learning curve than Provider
- ❌ More concepts to learn

**When to use:** Medium to large apps, when you want type safety and testability

---

## 4. BLoC (Business Logic Component)

**Android Equivalent:** ViewModel + StateFlow/LiveData (more structured)

```yaml
dependencies:
  flutter_bloc: ^9.1.4
```

### Basic Example

```dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

// 1. Events (a sealed class, like in Kotlin)
sealed class CounterEvent {}

final class Incremented extends CounterEvent {}

final class Decremented extends CounterEvent {}

final class Reset extends CounterEvent {}

// 2. Bloc: events in, states out. Here the state is just an int.
class CounterBloc extends Bloc<CounterEvent, int> {
  CounterBloc() : super(0) {
    on<Incremented>((event, emit) => emit(state + 1));
    on<Decremented>((event, emit) => emit(state - 1));
    on<Reset>((event, emit) => emit(0));
  }
}

// 3. Provide the Bloc
void main() {
  runApp(
    BlocProvider(
      create: (context) => CounterBloc(),
      child: const MaterialApp(home: CounterScreen()),
    ),
  );
}

// 4. Consume with BlocBuilder
class CounterScreen extends StatelessWidget {
  const CounterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Counter')),
      body: BlocBuilder<CounterBloc, int>(
        builder: (context, count) => Center(child: Text('Count: $count')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.read<CounterBloc>().add(Incremented()),
        child: const Icon(Icons.add),
      ),
    );
  }
}
```

### Advanced Example (Real-world)

```dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'models.dart';
import 'user_repository.dart';

// Events
sealed class UserEvent {}

final class UserRequested extends UserEvent {
  UserRequested(this.userId);
  final int userId;
}

final class LoggedOut extends UserEvent {}

// States
sealed class UserState {}

final class UserInitial extends UserState {}

final class UserLoading extends UserState {}

final class UserLoaded extends UserState {
  UserLoaded(this.user);
  final Profile user;
}

final class UserError extends UserState {
  UserError(this.message);
  final String message;
}

// Bloc
class UserBloc extends Bloc<UserEvent, UserState> {
  UserBloc(this._repository) : super(UserInitial()) {
    on<UserRequested>(_onRequested);
    on<LoggedOut>((event, emit) => emit(UserInitial()));
  }

  final UserRepository _repository;

  Future<void> _onRequested(
    UserRequested event,
    Emitter<UserState> emit,
  ) async {
    emit(UserLoading());
    try {
      emit(UserLoaded(await _repository.getUser(event.userId)));
    } catch (e) {
      emit(UserError('$e'));
    }
  }
}

// BlocConsumer = builder (UI) + listener (one-off effects)
class UserProfileScreen extends StatelessWidget {
  const UserProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<UserBloc, UserState>(
      listener: (context, state) {
        if (state case UserError(:final message)) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(message)));
        }
      },
      // The compiler checks that every state is handled.
      builder: (context, state) => switch (state) {
        UserInitial() || UserError() => const Center(child: Text('No user')),
        UserLoading() => const Center(child: CircularProgressIndicator()),
        UserLoaded(:final user) => Column(
          children: [
            Text('Name: ${user.name}'),
            Text('Email: ${user.email}'),
            ElevatedButton(
              onPressed: () => context.read<UserBloc>().add(LoggedOut()),
              child: const Text('Logout'),
            ),
          ],
        ),
      },
    );
  }
}
```

**Pros:**
- ✅ Clear separation of concerns
- ✅ Predictable state changes
- ✅ Excellent for complex state
- ✅ Great testing support
- ✅ Every change is traceable with a `BlocObserver`

**Cons:**
- ❌ Lots of boilerplate
- ❌ Steeper learning curve
- ❌ Overkill for simple apps

**When to use:** Large apps, complex state logic, team projects requiring strict patterns

---

## 5. GetX (All-in-one)

**Android Equivalent:** - (unique to Flutter)

```yaml
dependencies:
  get: ^4.7.3
```

### Basic Example

```dart
// 1. Create Controller
class CounterController extends GetxController {
  var count = 0.obs;  // Observable

  void increment() => count++;
  void decrement() => count--;
  void reset() => count.value = 0;
}

// 2. No provider needed!
void main() {
  runApp(MyApp());
}

// 3. Use Get.put to inject
class CounterScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final controller = Get.put(CounterController());

    return Scaffold(
      appBar: AppBar(title: Text('Counter')),
      body: Center(
        child: Obx(() => Text('Count: ${controller.count}')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: controller.increment,
        child: Icon(Icons.add),
      ),
    );
  }
}
```

### Advanced Example

```dart
// User controller
class UserController extends GetxController {
  final UserRepository _repository = Get.find();

  final Rx<User?> user = Rx<User?>(null);
  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadUser(1);
  }

  Future<void> loadUser(int id) async {
    try {
      isLoading.value = true;
      error.value = '';
      user.value = await _repository.getUser(id);
    } catch (e) {
      error.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  void logout() {
    user.value = null;
  }
}

// Usage
class UserProfileScreen extends StatelessWidget {
  final controller = Get.find<UserController>();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) {
        return Center(child: CircularProgressIndicator());
      }

      if (controller.error.value.isNotEmpty) {
        return Center(child: Text('Error: ${controller.error.value}'));
      }

      final user = controller.user.value;
      if (user == null) {
        return Center(child: Text('No user'));
      }

      return Column(
        children: [
          Text('Name: ${user.name}'),
          Text('Email: ${user.email}'),
          ElevatedButton(
            onPressed: controller.logout,
            child: Text('Logout'),
          ),
        ],
      );
    });
  }
}

// Navigation (bonus feature)
Get.to(() => UserProfileScreen());  // Navigate
Get.back();  // Go back
Get.snackbar('Success', 'User updated');  // Show snackbar
```

**Pros:**
- ✅ Minimal boilerplate
- ✅ Very easy to learn
- ✅ Includes navigation, dialogs, etc.
- ✅ Fast development

**Cons:**
- ❌ Magic/"black box" behavior
- ❌ Global state can be messy
- ❌ Not recommended by Flutter team
- ❌ Can lead to bad practices

**When to use:** Rapid prototyping, simple apps, solo projects

---

## 6. MobX

**Android Equivalent:** MobX Android

```yaml
dependencies:
  mobx: ^2.8.1
  flutter_mobx: ^2.5.1

dev_dependencies:
  build_runner: ^2.16.0
  mobx_codegen: ^2.8.1
```

```dart
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobx/mobx.dart';

part 'counter_store.g.dart';

class CounterStore = CounterStoreBase with _$CounterStore;

abstract class CounterStoreBase with Store {
  @observable
  int count = 0;

  @action
  void increment() => count++;

  @action
  void decrement() => count--;

  @computed
  bool get isEven => count % 2 == 0;
}

class CounterScreen extends StatefulWidget {
  const CounterScreen({super.key});

  @override
  State<CounterScreen> createState() => _CounterScreenState();
}

class _CounterScreenState extends State<CounterScreen> {
  final store = CounterStore();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Counter')),
      body: Center(
        child: Observer(
          builder: (_) => Column(
            children: [
              Text('Count: ${store.count}'),
              Text('Is even: ${store.isEven}'),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: store.increment,
        child: const Icon(Icons.add),
      ),
    );
  }
}
```

**Pros:**
- ✅ Reactive and transparent
- ✅ Minimal boilerplate
- ✅ Computed values

**Cons:**
- ❌ Requires code generation
- ❌ Smaller community in Flutter

**When to use:** If you love MobX from other platforms

---

## Comparison Matrix

| Feature | setState | Provider | Riverpod | BLoC | GetX | MobX |
|---------|----------|----------|----------|------|------|------|
| **Learning Curve** | Easy | Easy | Medium | Hard | Easy | Medium |
| **Boilerplate** | None | Low | Low | High | Minimal | Low |
| **Testability** | Poor | Good | Excellent | Excellent | Good | Good |
| **Scalability** | Poor | Good | Excellent | Excellent | Good | Good |
| **Documentation** | Excellent | Excellent | Good | Excellent | Good | Good |
| **Community** | ✅ | ✅ | ✅ | ✅ | ⚠️ | ⚠️ |
| **Flutter Team** | ✅ | ✅ | ❌ | ❌ | ❌ | ❌ |
| **Type Safety** | ✅ | ✅ | ✅✅ | ✅ | ⚠️ | ✅ |
| **Code Generation** | ❌ | ❌ | ❌ | ❌ | ❌ | ✅ |

## When to Use Each

### Use setState when:
- Simple local UI state
- Toggle buttons, checkboxes
- Form validation in a single screen
- Temporary UI state

### Use Provider when:
- Small to medium apps
- Learning Flutter
- Need simple DI
- Team prefers simplicity

### Use Riverpod when:
- Medium to large apps
- Want type safety
- Complex dependency graphs
- Need excellent testing

### Use BLoC when:
- Large enterprise apps
- Complex business logic
- Team needs strict patterns
- Every state change must be traceable

### Use GetX when:
- Rapid prototyping
- Small projects
- Solo developer
- Want simplicity over best practices

### Use MobX when:
- Coming from React/MobX background
- Want reactive programming
- Comfortable with code generation

## Recommended Approach

**For most developers:**

1. **Learn `setState` and `ChangeNotifier` first.** Flutter's architecture guide builds MVVM on them, with Provider for dependency injection
2. **Use Riverpod** when you want compile-time safety and built-in async state
3. **Consider BLoC** for large teams that want strict event and state patterns

**Migration path:**
```
setState → Provider → Riverpod
                    ↘ BLoC (for strict patterns)
```

## Real-world Example Comparison

Let's build a simple user profile screen with each approach:

**Requirement:** Load user data, show loading state, handle errors

See implementations in previous sections for full code examples.

## Best Practices (All Approaches)

1. **Keep state immutable** - Use `copyWith` or `freezed`
2. **Separate business logic** - Don't mix with UI
3. **Test your state** - Write unit tests
4. **Use const widgets** - Improve performance
5. **Dispose resources** - Cancel streams, timers
6. **Handle errors** - Always catch exceptions
7. **Loading states** - Show progress indicators
8. **Debounce user input** - For search, etc.

## Next Steps

Now that you understand state management, let's explore navigation and routing in [Section 8: Navigation & Routing](./08-navigation-routing.md).
