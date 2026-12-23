export interface Task {
  id: string;
  title: string;
  notes: string;
  done: boolean;
}

export interface TaskRepository {
  list(signal?: AbortSignal): Promise<Task[]>;
  get(id: string, signal?: AbortSignal): Promise<Task>;
  create(title: string): Promise<Task>;
  setDone(id: string, done: boolean): Promise<Task>;
  remove(id: string): Promise<void>;
}
