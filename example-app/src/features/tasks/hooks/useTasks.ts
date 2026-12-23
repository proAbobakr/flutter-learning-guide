// These hooks are the ViewModels. TanStack Query owns server state (loading, error, cache).
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';

import { useServices } from '../../../core/di/ServicesProvider';
import { Task } from '../domain/Task';
import { useSettings } from './useSettings';

const keys = {
  all: ['tasks'] as const,
  one: (id: string) => ['tasks', id] as const,
};

export function useTaskList() {
  const { tasks } = useServices();
  const filter = useSettings((s) => s.filter);
  return useQuery({
    queryKey: keys.all,
    queryFn: ({ signal }) => tasks.list(signal),
    select: (all) => all.filter((task) => filter === 'all' || task.done === (filter === 'done')),
  });
}

export function useTask(id: string) {
  const { tasks } = useServices();
  return useQuery({ queryKey: keys.one(id), queryFn: ({ signal }) => tasks.get(id, signal) });
}

export function useCreateTask() {
  const { tasks } = useServices();
  const client = useQueryClient();
  return useMutation({
    mutationFn: (title: string) => tasks.create(title),
    onSuccess: () => client.invalidateQueries({ queryKey: keys.all }),
  });
}

export function useToggleTask() {
  const { tasks } = useServices();
  const client = useQueryClient();
  return useMutation({
    mutationFn: (task: Task) => tasks.setDone(task.id, !task.done),
    // Optimistic update: flip the row now, roll back if the request fails.
    onMutate: async (task) => {
      await client.cancelQueries({ queryKey: keys.all });
      const previous = client.getQueryData<Task[]>(keys.all);
      client.setQueryData<Task[]>(keys.all, (list) =>
        list?.map((item) => (item.id === task.id ? { ...item, done: !item.done } : item)),
      );
      return { previous };
    },
    onError: (_error, _task, context) => client.setQueryData(keys.all, context?.previous),
    onSettled: () => client.invalidateQueries({ queryKey: keys.all }),
  });
}

export function useDeleteTask() {
  const { tasks } = useServices();
  const client = useQueryClient();
  return useMutation({
    mutationFn: (id: string) => tasks.remove(id),
    onSuccess: (_result, id) => {
      client.removeQueries({ queryKey: keys.one(id) });
      return client.invalidateQueries({ queryKey: keys.all, exact: true });
    },
  });
}
