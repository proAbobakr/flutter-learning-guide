import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:task_flow/core/network/api_client.dart';
import 'package:task_flow/core/network/api_exception.dart';
import 'package:task_flow/core/network/fake_server.dart';
import 'package:task_flow/features/tasks/data/task_repository.dart';

void main() {
  late FakeServer server;
  late TaskRepository repository;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    server = FakeServer(
      await SharedPreferences.getInstance(),
      latency: Duration.zero,
    );
    repository = TaskRepository(
      ApiClient(baseUrl: 'https://fake.local', adapter: server),
    );
  });

  test('creates, updates and deletes a task', () async {
    final created = await repository.create('Write tests', '');
    expect((await repository.fetchAll()).first.title, 'Write tests');

    await repository.update(created.copyWith(done: true));
    expect((await repository.fetchAll()).first.done, isTrue);

    await repository.delete(created.id);
    expect(
      (await repository.fetchAll()).map((t) => t.id),
      isNot(contains(created.id)),
    );
  });

  test('maps a lost connection to NetworkException', () {
    server.offline = true;
    expect(repository.fetchAll(), throwsA(isA<NetworkException>()));
  });

  test('maps a missing task to ServerException 404', () {
    expect(
      repository.delete(999),
      throwsA(
        isA<ServerException>().having((e) => e.statusCode, 'status', 404),
      ),
    );
  });
}
