// The Hilt module of this app: build the object graph once, hand it down through context.
import { createContext, ReactNode, useContext } from 'react';

import { createFakeServer } from '../../features/tasks/data/fakeServer';
import { RestTaskRepository } from '../../features/tasks/data/RestTaskRepository';
import { useSettings } from '../../features/tasks/hooks/useSettings';
import { TaskRepository } from '../../features/tasks/domain/Task';
import { fetchTransport, HttpClient } from '../network/httpClient';

export interface Services {
  tasks: TaskRepository;
}

export function createServices(): Services {
  const apiUrl = process.env.EXPO_PUBLIC_API_URL;
  const http = new HttpClient({
    baseUrl: apiUrl ?? 'https://fake.local',
    transport: apiUrl
      ? fetchTransport
      : createFakeServer({ isOffline: () => useSettings.getState().offline }),
    // An auth interceptor would add the Authorization header here.
    interceptors: [(request) => ({ ...request, headers: { ...request.headers, 'X-Client': 'example-app' } })],
  });
  return { tasks: new RestTaskRepository(http) };
}

const ServicesContext = createContext<Services | null>(null);

export function ServicesProvider({ services, children }: { services: Services; children: ReactNode }) {
  return <ServicesContext.Provider value={services}>{children}</ServicesContext.Provider>;
}

export function useServices(): Services {
  const services = useContext(ServicesContext);
  if (!services) throw new Error('useServices must be used inside ServicesProvider');
  return services;
}
