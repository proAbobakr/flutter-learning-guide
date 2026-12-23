# Shop: monolith and microservices side by side

One shop API built twice, plus a Flutter app that works with either.
It goes with [section 10](../../10-architecture-patterns.md).

```
Monolith                      Microservices

app ──> monolith :8080        app ──> gateway :8080
        (all in one)                   ├──> products  :8081
                                       └──> orders    :8084
                                             ├──> products  :8081
                                             ├──> inventory :8082
                                             └──> payments  :8083
```

`simulator.html` is a browser simulation of the same rules. Open it to try the
failure cases without installing anything.

## Run it

Start **one** backend:

```bash
# Monolith
cd backend && dart pub get && dart run bin/monolith.dart

# Microservices, without Docker (macOS, Linux or Git Bash)
./run-microservices.sh

# Microservices, with Docker
docker compose up --build
```

Then start the app in a second terminal:

```bash
cd app
flutter run -d chrome     # or an Android emulator
```

For a real phone, pass your computer's address:
`flutter run --dart-define=API_URL=http://192.168.1.10:8080`

## Try these

| Do this | What you see |
|---|---|
| Buy the laptop | `402` card declined, and its reserved stock is returned |
| Stop `payments`, buy a keyboard | `503`, but the product list still loads |
| Stop `products` | Both listing and buying fail |
| Stop the monolith | Everything fails |

## Where to look

| File | What it teaches |
|---|---|
| `backend/lib/src/contracts.dart` | The service boundaries |
| `backend/lib/src/order_processor.dart` | Saga (undo steps) and idempotency |
| `backend/lib/src/remote.dart` | A method call turned into a network call |
| `backend/lib/src/http.dart` | Timeouts and error status codes |
| `backend/lib/shop.dart` | The only place the two architectures differ |
| `app/lib/shop_model.dart` | Safe retry from a phone |

## Tests

```bash
cd backend && dart test     # same behaviour checks on both architectures
cd app && flutter test      # add --platform chrome to test the web build
```

## When to use which

Start with a monolith that has clear boundaries, like `contracts.dart`.
Split a part out when you have a concrete reason: it must scale or deploy on
its own, its failure must not stop the rest, or a separate team owns it.

## What this leaves out

This is a teaching project. Do not deploy it as it is.

- Data lives in memory, so restarting a process forgets it.
- A refund or release that fails is only logged. Real systems save it and
  retry (the *outbox* pattern).
- Idempotency keys are not saved, expired or checked against the request body.
- There is no authentication, HTTPS or tracing, and CORS allows any origin.
