# Section 8: Navigation & Routing

## Introduction

Navigation in Flutter works differently from Android's Activity/Fragment navigation. This section covers Flutter's navigation approaches and compares them with Android's Navigation Component.

## Android Navigation Review

**Android (Navigation Component):**
```kotlin
// Navigate to destination
findNavController().navigate(R.id.userProfileFragment)

// Navigate with arguments
val args = Bundle().apply {
    putInt("userId", 123)
}
findNavController().navigate(R.id.userProfileFragment, args)

// Navigate back
findNavController().navigateUp()

// Deep linking
<nav-graph>
    <deepLink app:uri="myapp://user/{userId}" />
</nav-graph>
```

## Flutter Navigation Approaches

### 1. Navigator 1.0 (Basic, Imperative)

**Android Equivalent:** Manual Fragment transactions

#### Basic Navigation

```dart
// Push new screen
Navigator.push(
  context,
  MaterialPageRoute(builder: (context) => UserScreen()),
);

// Pop current screen
Navigator.pop(context);

// Pop with result
Navigator.pop(context, result);

// Push and wait for result
final result = await Navigator.push(
  context,
  MaterialPageRoute(builder: (context) => UserScreen()),
);
```

#### Named Routes

```dart
// Define routes in MaterialApp
class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      initialRoute: '/',
      routes: {
        '/': (context) => HomeScreen(),
        '/user': (context) => UserScreen(),
        '/settings': (context) => SettingsScreen(),
      },
    );
  }
}

// Navigate using named routes
Navigator.pushNamed(context, '/user');

// With arguments
Navigator.pushNamed(
  context,
  '/user',
  arguments: {'userId': 123},
);

// Retrieve arguments
class UserScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments as Map;
    final userId = args['userId'];

    return Scaffold(
      appBar: AppBar(title: Text('User $userId')),
    );
  }
}
```

#### Advanced Navigation Operations

```dart
// Push and remove all previous routes
Navigator.pushNamedAndRemoveUntil(
  context,
  '/home',
  (route) => false,  // Remove all
);

// Replace current route
Navigator.pushReplacementNamed(context, '/login');

// Pop until specific route
Navigator.popUntil(context, ModalRoute.withName('/home'));

// Can pop? (check if can go back)
if (Navigator.canPop(context)) {
  Navigator.pop(context);
}
```

#### Custom Transitions

```dart
Navigator.push(
  context,
  PageRouteBuilder(
    pageBuilder: (context, animation, secondaryAnimation) => UserScreen(),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      const begin = Offset(1.0, 0.0);
      const end = Offset.zero;
      const curve = Curves.ease;

      var tween = Tween(begin: begin, end: end).chain(
        CurveTween(curve: curve),
      );

      return SlideTransition(
        position: animation.drive(tween),
        child: child,
      );
    },
  ),
);
```

---

### 2. Navigator 2.0 (Declarative)

**Android Equivalent:** Navigation Component with NavGraph

More complex but provides:
- Deep linking support
- Web URL support
- Declarative routing
- Better state management

```dart
import 'package:material_ui/material_ui.dart';

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  String? _selectedUserId;

  @override
  Widget build(BuildContext context) {
    final userId = _selectedUserId;
    return MaterialApp(
      home: Navigator(
        // The back stack is a list that you build from state
        pages: [
          MaterialPage(
            key: const ValueKey('home'),
            child: Scaffold(
              body: TextButton(
                onPressed: () => setState(() => _selectedUserId = '123'),
                child: const Text('Open user'),
              ),
            ),
          ),
          if (userId != null)
            MaterialPage(
              key: const ValueKey('user'),
              child: Scaffold(appBar: AppBar(title: Text('User $userId'))),
            ),
        ],
        // Called after a page is popped, so keep the state in step
        onDidRemovePage: (page) {
          if (page.key == const ValueKey('user')) _selectedUserId = null;
        },
      ),
    );
  }
}
```

---

### 3. go_router (Recommended)

**Android Equivalent:** Navigation Component

```yaml
dependencies:
  go_router: ^18.2.1
```

#### Basic Setup

```dart
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

final router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) => const Screen('Home')),
    GoRoute(
      path: '/user/:id',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return Screen('User $id');
      },
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const Screen('Settings'),
      routes: [
        // Nested route: /settings/profile
        GoRoute(
          path: 'profile',
          builder: (context, state) => const Screen('Profile'),
        ),
      ],
    ),
    // Query parameters: /search?q=flutter
    GoRoute(
      path: '/search',
      builder: (context, state) =>
          Screen('Search ${state.uri.queryParameters['q'] ?? ''}'),
    ),
  ],
  errorBuilder: (context, state) => Screen('${state.error}'),
);

void main() => runApp(MaterialApp.router(routerConfig: router));

class Screen extends StatelessWidget {
  const Screen(this.title, {super.key});
  final String title;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: TextButton(
      onPressed: () async {
        context.go('/user/123'); // Replace the stack to match the URL
        context.push('/settings'); // Push on top
        final color = await context.push<String>('/settings'); // Get a result
        debugPrint(color);
        if (context.mounted) context.pop('red'); // Go back with a result
      },
      child: const Text('Navigate'),
    ),
  );
}
```

#### Guards and persistent bottom navigation

```dart
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

// Screen is the small placeholder widget from the basic setup above

final auth = ValueNotifier<bool>(false); // true when signed in

final router = GoRouter(
  initialLocation: '/home',
  refreshListenable: auth, // Re-run redirect when auth changes
  redirect: (context, state) {
    final goingToLogin = state.matchedLocation == '/login';
    if (!auth.value && !goingToLogin) return '/login';
    if (auth.value && goingToLogin) return '/home';
    return null; // No redirect
  },
  routes: [
    GoRoute(path: '/login', builder: (context, state) => const Screen('Login')),
    // Bottom navigation with a separate back stack per tab
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => ScaffoldWithNavBar(shell: shell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/home',
              builder: (context, state) => const Screen('Home'),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/profile',
              builder: (context, state) => const Screen('Profile'),
            ),
          ],
        ),
      ],
    ),
  ],
);

class ScaffoldWithNavBar extends StatelessWidget {
  const ScaffoldWithNavBar({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (index) => shell.goBranch(
          index,
          initialLocation: index == shell.currentIndex,
        ),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
```

#### Type-safe Routes

Like Safe Args. Add `go_router_builder` and `build_runner` to `dev_dependencies`, then run
`dart run build_runner build`.

```dart
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';


part 'go_typed.g.dart';

@TypedGoRoute<HomeRoute>(
  path: '/',
  routes: [TypedGoRoute<UserRoute>(path: 'user/:userId')],
)
class HomeRoute extends GoRouteData with $HomeRoute {
  const HomeRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const Screen('Home');
}

class UserRoute extends GoRouteData with $UserRoute {
  const UserRoute({required this.userId});
  final int userId;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      Screen('User $userId');
}

final router = GoRouter(routes: $appRoutes);

// Navigate, with arguments checked by the compiler
void open(BuildContext context) => const UserRoute(userId: 123).go(context);
```

---

### 4. auto_route (Code Generation)

**Android Equivalent:** SafeArgs

```yaml
dependencies:
  auto_route: ^11.2.0

dev_dependencies:
  auto_route_generator: ^10.7.0
  build_runner: ^2.16.0
```

```dart
import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';

part 'app_router.gr.dart';

@AutoRouterConfig()
class AppRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
    AutoRoute(page: HomeRoute.page, initial: true),
    AutoRoute(page: UserRoute.page),
  ];
}

@RoutePage()
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: ElevatedButton(
      onPressed: () => context.router.push(UserRoute(userId: 123)),
      child: const Text('Go to user'),
    ),
  );
}

@RoutePage()
class UserScreen extends StatelessWidget {
  const UserScreen({super.key, required this.userId});
  final int userId;

  @override
  Widget build(BuildContext context) =>
      Scaffold(appBar: AppBar(title: Text('User $userId')));
}

void main() {
  final appRouter = AppRouter();
  runApp(MaterialApp.router(routerConfig: appRouter.config()));
}
```

---

## Passing Data Between Screens

### Android Approach

```kotlin
// Send data
val intent = Intent(this, UserActivity::class.java).apply {
    putExtra("userId", 123)
}
startActivity(intent)

// Receive data
val userId = intent.getIntExtra("userId", -1)

// Result
val launcher = registerForActivityResult(StartActivityForResult()) { result ->
    if (result.resultCode == RESULT_OK) {
        val value = result.data?.getStringExtra("result")
    }
}
launcher.launch(intent)
```

### Flutter Approach

#### Forward Navigation

```dart
// Send data via constructor
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => UserScreen(userId: 123),
  ),
);

class UserScreen extends StatelessWidget {
  final int userId;

  const UserScreen({required this.userId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('User $userId')),
    );
  }
}
```

#### Return Data

```dart
// Screen 1: Push and wait for result
final result = await Navigator.push(
  context,
  MaterialPageRoute(builder: (context) => SelectColorScreen()),
);

if (result != null) {
  print('Selected color: $result');
}

// Screen 2: Pop with result
class SelectColorScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context, 'Red'),
            child: Text('Red'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, 'Blue'),
            child: Text('Blue'),
          ),
        ],
      ),
    );
  }
}
```

---

## Bottom Navigation & Tabs

### Android (BottomNavigationView)

```kotlin
bottomNavigationView.setOnItemSelectedListener { item ->
    when (item.itemId) {
        R.id.nav_home -> showFragment(HomeFragment())
        R.id.nav_profile -> showFragment(ProfileFragment())
    }
    true
}
```

### Flutter

```dart
class MainScreen extends StatefulWidget {
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    HomeScreen(),
    SearchScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Search',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
```

### With go_router (Persistent State)

Use `StatefulShellRoute`, shown in "Guards and persistent bottom navigation" above. Each tab
keeps its own back stack.

---

## Deep Linking

### Android

```xml
<!-- AndroidManifest.xml -->
<intent-filter>
    <action android:name="android.intent.action.VIEW" />
    <category android:name="android.intent.category.DEFAULT" />
    <category android:name="android.intent.category.BROWSABLE" />
    <data
        android:scheme="https"
        android:host="myapp.com"
        android:pathPrefix="/user" />
</intent-filter>
```

### Flutter with go_router

Flutter passes incoming links to the router by default. HTTPS App Links also need
`autoVerify` and an `assetlinks.json` file on your domain.

**AndroidManifest.xml:**
```xml
<intent-filter android:autoVerify="true">
    <action android:name="android.intent.action.VIEW" />
    <category android:name="android.intent.category.DEFAULT" />
    <category android:name="android.intent.category.BROWSABLE" />
    <data android:scheme="myapp" />
    <data android:scheme="https" android:host="myapp.com" />
</intent-filter>
```

**Go Router:**
```dart
final router = GoRouter(
  routes: [
    GoRoute(
      path: '/user/:id',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return UserScreen(userId: id);
      },
    ),
  ],
);

// Deep link automatically handled:
// myapp://user/123
// https://myapp.com/user/123
```

---

## Dialogs & Bottom Sheets

### Dialogs

```dart
// Show dialog
showDialog(
  context: context,
  builder: (context) {
    return AlertDialog(
      title: Text('Confirm'),
      content: Text('Are you sure?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text('OK'),
        ),
      ],
    );
  },
);

// Wait for result
final confirmed = await showDialog<bool>(
  context: context,
  builder: (context) => ConfirmDialog(),
);
```

### Bottom Sheets

```dart
// Modal bottom sheet
showModalBottomSheet(
  context: context,
  builder: (context) {
    return Container(
      height: 200,
      child: Column(
        children: [
          ListTile(
            leading: Icon(Icons.share),
            title: Text('Share'),
            onTap: () => Navigator.pop(context, 'share'),
          ),
          ListTile(
            leading: Icon(Icons.delete),
            title: Text('Delete'),
            onTap: () => Navigator.pop(context, 'delete'),
          ),
        ],
      ),
    );
  },
);
```

---

## Navigation Comparison

| Android | Flutter (Navigator 1.0) | Flutter (go_router) |
|---------|------------------------|---------------------|
| `startActivity()` | `Navigator.push()` | `context.push()` or `context.go()` |
| `finish()` | `Navigator.pop()` | `context.pop()` |
| Activity Result API | `await Navigator.push()` | `await context.push<T>()` |
| Deep linking | Intent filters | Automatic |
| BackStack | Navigator stack | Router state |
| SafeArgs | Constructor arguments | `go_router_builder` typed routes |

---

## Best Practices

1. **Use go_router for new apps** - Best for most use cases
2. **Avoid `MaterialApp.routes`** - Flutter's docs no longer recommend named routes
3. **Type safety** - Use typed route parameters
4. **Handle back button** - Use `PopScope` for confirmation
5. **Deep linking** - Set up from the start
6. **Navigation service** - For navigation outside widgets
7. **Route guards** - Implement authentication checks
8. **Persistent state** - For bottom nav, use shell routes

### Confirm Before Leaving

```dart
import 'package:material_ui/material_ui.dart';

// Confirm before leaving (replaces WillPopScope)
class EditScreen extends StatelessWidget {
  const EditScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final leave = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Discard changes?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Stay'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Discard'),
              ),
            ],
          ),
        );
        if (leave == true && context.mounted) Navigator.pop(context);
      },
      child: const Scaffold(body: Text('Form')),
    );
  }
}
```

### Navigation Service (for non-widget contexts)

```dart
class NavigationService {
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  Future<dynamic> navigateTo(String routeName, {dynamic arguments}) {
    return navigatorKey.currentState!.pushNamed(routeName, arguments: arguments);
  }

  void goBack() {
    return navigatorKey.currentState!.pop();
  }
}

// In MaterialApp
final navigationService = NavigationService();

MaterialApp(
  navigatorKey: navigationService.navigatorKey,
  routes: {...},
);

// Use anywhere
navigationService.navigateTo('/home');
```

---

## Recommended Approach

**For most developers:**

1. **Small app**: `Navigator.push` with `MaterialPageRoute`
2. **Deep links, web or guards**: go_router
3. **Code-generated routing**: go_router typed routes, or auto_route

---

## Next Steps

Now that you understand navigation, let's explore best practices and tips in [Section 9: Best Practices & Tips](./09-best-practices.md).
