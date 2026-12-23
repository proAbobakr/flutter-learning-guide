// One counter, three ways. Each exposes useStars() (read) and useAddStar() (write).
import { configureStore, createSlice } from '@reduxjs/toolkit';
import { createContext, ReactNode, useContext, useMemo, useReducer } from 'react';
import { useDispatch, useSelector } from 'react-redux';
import { create } from 'zustand';

// 1. Context + useReducer
const StarsContext = createContext<{ stars: number; add: () => void } | null>(null);

export function StarsProvider({ children }: { children: ReactNode }) {
  const [stars, add] = useReducer((n: number) => n + 1, 0);
  const value = useMemo(() => ({ stars, add }), [stars]);
  return <StarsContext.Provider value={value}>{children}</StarsContext.Provider>;
}

const useStarsContext = () => {
  const value = useContext(StarsContext);
  if (!value) throw new Error('Missing StarsProvider');
  return value;
};

// 2. Redux Toolkit
const starsSlice = createSlice({
  name: 'stars',
  initialState: { value: 0 },
  reducers: {
    added: (state) => {
      state.value += 1;
    },
  },
});

export const createLabStore = () => configureStore({ reducer: { stars: starsSlice.reducer } });
type LabState = ReturnType<ReturnType<typeof createLabStore>['getState']>;

// 3. Zustand
const useStarStore = create<{ stars: number; add: () => void }>((set) => ({
  stars: 0,
  add: () => set((s) => ({ stars: s.stars + 1 })),
}));

export interface Approach {
  name: string;
  note: string;
  useStars: () => number;
  useAddStar: () => () => void;
}

export const approaches: Approach[] = [
  {
    name: 'Context',
    note: 'Every consumer renders when the value changes.',
    useStars: () => useStarsContext().stars,
    useAddStar: () => useStarsContext().add,
  },
  {
    name: 'Redux Toolkit',
    note: 'Components render only when their selected slice changes.',
    useStars: () => useSelector((s: LabState) => s.stars.value),
    useAddStar: () => {
      const dispatch = useDispatch();
      return () => dispatch(starsSlice.actions.added());
    },
  },
  {
    name: 'Zustand',
    note: 'Selectors like Redux, with no provider or actions file.',
    useStars: () => useStarStore((s) => s.stars),
    useAddStar: () => useStarStore((s) => s.add),
  },
];
