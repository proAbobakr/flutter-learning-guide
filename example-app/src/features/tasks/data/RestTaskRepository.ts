import { HttpClient } from '../../../core/network/httpClient';
import { Task, TaskRepository } from '../domain/Task';

// Wire format. Keeping it separate means an API rename only touches this file.
export interface TaskDto {
  id: string;
  title: string;
  notes: string | null;
  is_done: boolean;
}

const toTask = (dto: TaskDto): Task => ({
  id: dto.id,
  title: dto.title,
  notes: dto.notes ?? '',
  done: dto.is_done,
});

export class RestTaskRepository implements TaskRepository {
  constructor(private readonly http: HttpClient) {}

  async list(signal?: AbortSignal) {
    return (await this.http.get<TaskDto[]>('/tasks', signal)).map(toTask);
  }

  async get(id: string, signal?: AbortSignal) {
    return toTask(await this.http.get<TaskDto>(`/tasks/${encodeURIComponent(id)}`, signal));
  }

  async create(title: string) {
    return toTask(await this.http.post<TaskDto>('/tasks', { title }));
  }

  async setDone(id: string, done: boolean) {
    return toTask(await this.http.patch<TaskDto>(`/tasks/${encodeURIComponent(id)}`, { is_done: done }));
  }

  remove(id: string) {
    return this.http.delete(`/tasks/${encodeURIComponent(id)}`);
  }
}
