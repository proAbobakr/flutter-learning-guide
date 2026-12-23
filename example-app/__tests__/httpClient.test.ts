import { HttpClient, Transport } from '../src/core/network/httpClient';
import { createFakeServer } from '../src/features/tasks/data/fakeServer';
import { RestTaskRepository } from '../src/features/tasks/data/RestTaskRepository';

const client = (transport: Transport, timeoutMs?: number) =>
  new HttpClient({ baseUrl: 'https://fake.local', transport, timeoutMs });

const respond = (status: number, body: string): Transport => async () => ({ status, text: async () => body });

test('maps HTTP, parse and network failures to ApiError', async () => {
  await expect(client(respond(500, '')).get('/x')).rejects.toMatchObject({ kind: 'http', status: 500 });
  await expect(client(respond(200, '<html>')).get('/x')).rejects.toMatchObject({ kind: 'parse' });
  const offline = createFakeServer({ latencyMs: 0, isOffline: () => true });
  await expect(client(offline).get('/tasks')).rejects.toMatchObject({ kind: 'network' });
});

test('times out a slow request', async () => {
  const slow = createFakeServer({ latencyMs: 1000 });
  await expect(client(slow, 10).get('/tasks')).rejects.toMatchObject({ kind: 'timeout' });
});

test('repository creates, updates and removes tasks', async () => {
  const repository = new RestTaskRepository(client(createFakeServer({ latencyMs: 0 })));

  const created = await repository.create('  Ship it ');
  expect(created).toMatchObject({ title: 'Ship it', notes: '', done: false });
  expect(await repository.setDone(created.id, true)).toMatchObject({ done: true });

  await repository.remove(created.id);
  await expect(repository.get(created.id)).rejects.toMatchObject({ status: 404 });
});
