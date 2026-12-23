# TaskFlow

A small but complete Flutter app that goes with the guide, written for Kotlin Android developers.

## Run

```bash
flutter pub get
flutter run            # Android, iOS or Chrome
flutter test
```

It needs no backend: `FakeServer` answers the REST calls inside the app.
To use a real one, pass `--dart-define=API_BASE_URL=https://your.api`. It must serve
`GET/POST /tasks` and `PUT/DELETE /tasks/{id}`.

## Where to look

| Topic | File | Android equivalent |
|---|---|---|
| Entry point and DI | `lib/main.dart`, `lib/core/providers.dart` | Application, Hilt |
| Lifecycle | `lib/app.dart` | ProcessLifecycleOwner |
| Navigation | `lib/core/router.dart` | Navigation Component |
| Network layer | `lib/core/network/` | Retrofit, OkHttp |
| Repository | `lib/features/tasks/data/` | Repository |
| Screen state | `lib/features/tasks/presentation/task_providers.dart` | ViewModel, StateFlow |
| setState, Provider, Riverpod, BLoC compared | `lib/features/state_lab/` | |

## Web showcase

```bash
flutter build web --release --no-web-resources-cdn
python3 ../showcase/build.py /tmp/showcase
```
