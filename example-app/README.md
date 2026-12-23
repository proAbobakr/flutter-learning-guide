# Task Lab: example app for the React Native guide

A small Expo + TypeScript task tracker that puts the guide's ideas into runnable code.

## Run it

```bash
cd example-app
npm install
npm start          # then press "a" for Android, or scan the QR code with Expo Go
npm run web        # in the browser
npm test           # Jest + React Native Testing Library
npm run typecheck
npm run showcase   # builds the shareable demo page into showcase/out/
```

No backend is needed: an in-memory fake server answers the requests. To use a real one, set `EXPO_PUBLIC_API_URL`. It must serve `/tasks` with the shape of `TaskDto` in `src/features/tasks/data/RestTaskRepository.ts`.

## Where to look

| Android | Here |
|---|---|
| OkHttp + Retrofit | `src/core/network/httpClient.ts` |
| MockWebServer | `src/features/tasks/data/fakeServer.ts` |
| Repository | `src/features/tasks/data/RestTaskRepository.ts` |
| Hilt module | `src/core/di/ServicesProvider.tsx` |
| ViewModel | `src/features/tasks/hooks/useTasks.ts` |
| DataStore | `src/features/tasks/hooks/useSettings.ts` |
| Fragment + RecyclerView | `src/features/tasks/screens/TaskListScreen.tsx` |
| Navigation Component | `src/app/App.tsx` |
| Lifecycle callbacks | `src/features/lifecycle/useLifecycleLog.ts` |

## Which state tool, when

- **Server data** (lists, loading, errors, cache): TanStack Query.
- **Small client state** shared across screens: Zustand.
- **Large app, strict event flow, time-travel debugging**: Redux Toolkit.
- **Rarely changing values** (theme, injected services): Context.

The "State lab" tab shows why Context suits rarely changing values: every consumer re-renders when the value changes.
