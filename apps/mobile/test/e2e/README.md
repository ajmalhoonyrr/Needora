# End-to-end tests

These run the real app widgets against a running backend, with one test phone for the customer and one for the professional.
Without `API_BASE_URL` they are skipped, so a normal `flutter test` still works.

1. Use a fresh demo database and start the backend (`PAYMENT_PROVIDER=test`), see `backend/README.md`.
2. From `apps/mobile`:

```
flutter test --dart-define=API_BASE_URL=http://127.0.0.1:8000 test/e2e/job_flow_test.dart
```

Run each file on its own fresh database. Screenshots go to `build/e2e`. Never point them at the live server.
