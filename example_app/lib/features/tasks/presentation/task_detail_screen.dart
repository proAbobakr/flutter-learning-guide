import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'task_actions.dart';
import 'task_providers.dart';

class TaskDetailScreen extends ConsumerWidget {
  const TaskDetailScreen({super.key, required this.taskId});

  final int taskId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(tasksProvider);
    final task = tasks.value?.where((t) => t.id == taskId).firstOrNull;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Task')),
      body: task == null
          ? Center(
              child: tasks.isLoading
                  ? const CircularProgressIndicator()
                  : const Text('Task not found.'),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(task.title, style: text.headlineSmall),
                const SizedBox(height: 8),
                Text(task.notes.isEmpty ? 'No notes.' : task.notes),
                const SizedBox(height: 16),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Done'),
                  value: task.done,
                  onChanged: (_) => runTaskAction(
                    context,
                    () => ref.read(tasksProvider.notifier).toggle(task),
                  ),
                ),
                OutlinedButton.icon(
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Delete task'),
                  onPressed: () async {
                    final router = GoRouter.of(context);
                    final deleted = await runTaskAction(
                      context,
                      () => ref.read(tasksProvider.notifier).remove(task.id),
                    );
                    if (deleted) router.go('/tasks');
                  },
                ),
              ],
            ),
    );
  }
}
