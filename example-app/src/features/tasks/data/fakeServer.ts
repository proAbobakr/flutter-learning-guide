// Stands in for a backend (like OkHttp's MockWebServer) so the app runs with no setup.
import { HttpRequest, Transport } from '../../../core/network/httpClient';
import { TaskDto } from './RestTaskRepository';

const seed: TaskDto[] = [
  { id: '1', title: 'Read the TypeScript chapter', notes: 'Compare union types with sealed classes.', is_done: true },
  { id: '2', title: 'Replace a RecyclerView with FlatList', notes: 'keyExtractor plays the role of stable IDs.', is_done: false },
  { id: '3', title: 'Write a custom hook as a ViewModel', notes: 'See features/tasks/hooks/useTasks.ts.', is_done: false },
  { id: '4', title: 'Compare the three stores', notes: 'Open the State lab tab and watch the render counts.', is_done: false },
];

interface FakeServerOptions {
  latencyMs?: number;
  isOffline?: () => boolean;
}

export function createFakeServer({ latencyMs = 500, isOffline = () => false }: FakeServerOptions = {}): Transport {
  let tasks = seed.map((task) => ({ ...task }));
  let nextId = seed.length + 1;

  const route = ({ method, url, body }: HttpRequest): [number, unknown] => {
    const match = /\/tasks(?:\/([^/?]+))?$/.exec(url);
    if (!match) return [404, { message: 'Unknown route' }];
    const id = match[1];

    if (!id) {
      if (method === 'GET') return [200, tasks];
      if (method === 'POST') {
        const { title } = JSON.parse(body ?? '{}');
        if (!title?.trim()) return [422, { message: 'Title is required' }];
        const task: TaskDto = { id: String(nextId++), title: title.trim(), notes: null, is_done: false };
        tasks = [task, ...tasks];
        return [201, task];
      }
    }

    const task = tasks.find((item) => item.id === id);
    if (!task) return [404, { message: 'Not found' }];
    if (method === 'GET') return [200, task];
    if (method === 'PATCH') {
      const updated = { ...task, ...JSON.parse(body ?? '{}') };
      tasks = tasks.map((item) => (item.id === id ? updated : item));
      return [200, updated];
    }
    if (method === 'DELETE') {
      tasks = tasks.filter((item) => item.id !== id);
      return [204, undefined];
    }
    return [405, { message: 'Method not allowed' }];
  };

  return (request, signal) =>
    new Promise((resolve, reject) => {
      const timer = setTimeout(() => {
        if (isOffline()) return reject(new TypeError('Network request failed'));
        const [status, payload] = route(request);
        const text = payload === undefined ? '' : JSON.stringify(payload);
        resolve({ status, text: () => Promise.resolve(text) });
      }, latencyMs);
      signal.addEventListener('abort', () => {
        clearTimeout(timer);
        reject(new Error('Aborted'));
      });
    });
}
