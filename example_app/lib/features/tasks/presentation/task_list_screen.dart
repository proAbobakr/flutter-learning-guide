import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/task.dart';
import 'add_task_sheet.dart';
import 'task_actions.dart';
import 'task_providers.dart';

class TaskListScreen extends ConsumerWidget {
  const TaskListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(visibleTasksProvider);
    final filter = ref.watch(taskFilterProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('TaskFlow'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.read(tasksProvider.notifier).refresh(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showAddTaskSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('New task'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: SegmentedButton<TaskFilter>(
              segments: const [
                ButtonSegment(value: TaskFilter.all, label: Text('All')),
                ButtonSegment(value: TaskFilter.open, label: Text('Open')),
                ButtonSegment(value: TaskFilter.done, label: Text('Done')),
              ],
              selected: {filter},
              onSelectionChanged: (s) =>
                  ref.read(taskFilterProvider.notifier).select(s.single),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => ref.read(tasksProvider.notifier).refresh(),
              child: switch (tasks) {
                AsyncValue(:final error?) => _Message(
                  text: '$error',
                  onRetry: () => ref.read(tasksProvider.notifier).refresh(),
                ),
                AsyncValue(:final value?) when value.isEmpty => const _Message(
                  text: 'Nothing here yet.',
                ),
                AsyncValue(:final value?) => ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(bottom: 88),
                  itemCount: value.length,
                  itemBuilder: (context, i) =>
                      _TaskTile(key: ValueKey(value[i].id), task: value[i]),
                ),
                _ => const Center(child: CircularProgressIndicator()),
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _TaskTile extends ConsumerWidget {
  const _TaskTile({super.key, required this.task});

  final Task task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(tasksProvider.notifier);
    return Dismissible(
      key: ValueKey('dismiss-${task.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Theme.of(context).colorScheme.errorContainer,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: const Icon(Icons.delete_outline),
      ),
      // Delete before the row animates away, so a failure keeps it in place.
      confirmDismiss: (_) =>
          runTaskAction(context, () => notifier.remove(task.id)),
      child: ListTile(
        leading: Checkbox(
          value: task.done,
          onChanged: (_) => runTaskAction(context, () => notifier.toggle(task)),
        ),
        title: Text(
          task.title,
          style: task.done
              ? const TextStyle(decoration: TextDecoration.lineThrough)
              : null,
        ),
        subtitle: task.notes.isEmpty
            ? null
            : Text(task.notes, maxLines: 1, overflow: TextOverflow.ellipsis),
        onTap: () => context.go('/tasks/${task.id}'),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, this.onRetry});

  final String text;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    // Scrollable so pull-to-refresh also works on empty and error states.
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(32),
      children: [
        Text(text, textAlign: TextAlign.center),
        if (onRetry != null)
          Center(
            child: TextButton(onPressed: onRetry, child: const Text('Retry')),
          ),
      ],
    );
  }
}
