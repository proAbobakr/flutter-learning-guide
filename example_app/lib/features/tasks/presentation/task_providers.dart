import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../data/task.dart';
import '../data/task_repository.dart';

final taskRepositoryProvider = Provider<TaskRepository>(
  (ref) => TaskRepository(ref.watch(apiClientProvider)),
);

/// The ViewModel: `AsyncValue` covers loading, data and error in one type.
class TasksNotifier extends AsyncNotifier<List<Task>> {
  TaskRepository get _repository => ref.read(taskRepositoryProvider);

  @override
  Future<List<Task>> build() => ref.watch(taskRepositoryProvider).fetchAll();

  Future<void> refresh() async {
    state = await AsyncValue.guard(_repository.fetchAll);
  }

  Future<void> add(String title, String notes) async {
    final created = await _repository.create(title, notes);
    state = AsyncData([created, ...await future]);
  }

  /// Optimistic update: change the UI first, roll back if the request fails.
  Future<void> toggle(Task task) async {
    _replace(task.copyWith(done: !task.done));
    try {
      await _repository.update(task.copyWith(done: !task.done));
    } catch (_) {
      _replace(task);
      rethrow;
    }
  }

  Future<void> remove(int id) async {
    await _repository.delete(id);
    state = AsyncData([
      for (final t in await future)
        if (t.id != id) t,
    ]);
  }

  void _replace(Task task) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData([for (final t in current) t.id == task.id ? task : t]);
  }
}

final tasksProvider = AsyncNotifierProvider<TasksNotifier, List<Task>>(
  TasksNotifier.new,
);

enum TaskFilter { all, open, done }

class TaskFilterNotifier extends Notifier<TaskFilter> {
  @override
  TaskFilter build() => TaskFilter.all;

  void select(TaskFilter filter) => state = filter;
}

final taskFilterProvider = NotifierProvider<TaskFilterNotifier, TaskFilter>(
  TaskFilterNotifier.new,
);

/// Derived state, like `combine()` on two StateFlows.
final visibleTasksProvider = Provider<AsyncValue<List<Task>>>((ref) {
  final filter = ref.watch(taskFilterProvider);
  return ref
      .watch(tasksProvider)
      .whenData(
        (tasks) => [
          for (final t in tasks)
            if (switch (filter) {
              TaskFilter.all => true,
              TaskFilter.open => !t.done,
              TaskFilter.done => t.done,
            })
              t,
        ],
      );
});
