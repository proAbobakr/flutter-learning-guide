// Client state: what the user chose on this device. Zustand + AsyncStorage ~ DataStore.
import AsyncStorage from '@react-native-async-storage/async-storage';
import { create } from 'zustand';
import { createJSONStorage, persist } from 'zustand/middleware';

export type Filter = 'all' | 'open' | 'done';

interface Settings {
  filter: Filter;
  offline: boolean;
  setFilter: (filter: Filter) => void;
  setOffline: (offline: boolean) => void;
}

export const useSettings = create<Settings>()(
  persist(
    (set) => ({
      filter: 'all',
      offline: false,
      setFilter: (filter) => set({ filter }),
      setOffline: (offline) => set({ offline }),
    }),
    {
      name: 'settings',
      storage: createJSONStorage(() => AsyncStorage),
      partialize: ({ filter }) => ({ filter }),
    },
  ),
);
