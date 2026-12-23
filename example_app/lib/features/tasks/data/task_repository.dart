import '../../../core/network/api_client.dart';
import 'task.dart';

class TaskRepository {
  const TaskRepository(this._api);

  final ApiClient _api;

  Future<List<Task>> fetchAll() async {
    final data = await _api.get('/tasks') as List;
    return [
      for (final json in data) Task.fromJson(json as Map<String, dynamic>),
    ];
  }

  Future<Task> create(String title, String notes) async {
    final data = await _api.post('/tasks', {
      'title': title,
      'notes': notes,
      'done': false,
    });
    return Task.fromJson(data! as Map<String, dynamic>);
  }

  Future<void> update(Task task) =>
      _api.put('/tasks/${task.id}', task.toJson());

  Future<void> delete(int id) => _api.delete('/tasks/$id');
}
