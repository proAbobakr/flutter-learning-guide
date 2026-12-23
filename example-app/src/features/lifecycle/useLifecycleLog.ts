import { useFocusEffect } from '@react-navigation/native';
import { useCallback, useEffect } from 'react';
import { AppState } from 'react-native';
import { create } from 'zustand';

interface LogState {
  entries: { id: number; text: string }[];
  add: (text: string) => void;
  clear: () => void;
}

let nextId = 0;

export const useLog = create<LogState>((set) => ({
  entries: [],
  add: (text) => set((s) => ({ entries: [{ id: nextId++, text }, ...s.entries].slice(0, 40) })),
  clear: () => set({ entries: [] }),
}));

export function useLifecycleLog(screen: string) {
  const add = useLog((s) => s.add);

  // ~ onCreate / onDestroy
  useEffect(() => {
    add(`${screen}: mounted`);
    return () => add(`${screen}: unmounted`);
  }, [add, screen]);

  // ~ onResume / onPause of one screen
  useFocusEffect(
    useCallback(() => {
      add(`${screen}: focused`);
      return () => add(`${screen}: blurred`);
    }, [add, screen]),
  );
}

// ~ ProcessLifecycleOwner: the whole app going to the background and back.
export function useAppStateLog() {
  const add = useLog((s) => s.add);
  useEffect(() => {
    const subscription = AppState.addEventListener('change', (state) => add(`App: ${state}`));
    return () => subscription.remove();
  }, [add]);
}
