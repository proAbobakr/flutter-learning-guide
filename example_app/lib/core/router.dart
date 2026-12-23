import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/settings/settings_screen.dart';
import '../features/state_lab/state_lab_screen.dart';
import '../features/tasks/presentation/task_detail_screen.dart';
import '../features/tasks/presentation/task_list_screen.dart';

/// The equivalent of a Navigation Component graph.
GoRouter createRouter() => GoRouter(
  initialLocation: '/tasks',
  routes: [
    // Each branch keeps its own back stack, like multiple back stacks on Android.
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => Scaffold(
        body: shell,
        bottomNavigationBar: NavigationBar(
          selectedIndex: shell.currentIndex,
          onDestinationSelected: (i) =>
              shell.goBranch(i, initialLocation: i == shell.currentIndex),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.checklist), label: 'Tasks'),
            NavigationDestination(
              icon: Icon(Icons.science_outlined),
              label: 'State Lab',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              label: 'Settings',
            ),
          ],
        ),
      ),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/tasks',
              builder: (context, state) => const TaskListScreen(),
              routes: [
                GoRoute(
                  path: ':id',
                  builder: (context, state) => TaskDetailScreen(
                    taskId: int.tryParse(state.pathParameters['id']!) ?? -1,
                  ),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/lab',
              builder: (context, state) => const StateLabScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/settings',
              builder: (context, state) => const SettingsScreen(),
            ),
          ],
        ),
      ],
    ),
  ],
);
