# Wiremit transfers practical: project guide

This is the reference for the submitted code, how to run it, what it demonstrates, and what remains outside the demo. The root [README](README.md) is the short startup guide.

## What was built

| Brief item | Implementation |
| --- | --- |
| Task 1: database and reports | PostgreSQL schema, sample records, and three reporting queries in `database/` |
| Task 2: fee correction | Integer cent calculation in `src/FeeCalculator.php`, checked against all five required examples |
| Task 3: API | Five endpoints in `src/Api.php` and `public/`, with validation and automated endpoint checks |
| Task 4: run anywhere | `Dockerfile`, `docker-compose.yml`, `.env.example`, GitHub Actions, and README |
| Task 5: presentation | Repeatable walkthrough below; the live presentation is done by the candidate |
| Optional client focus | Two screen Flutter demo for browser and Android in `mobile/` |

The project focuses on backend correctness and data integrity while showing a small mobile client. The mobile client uses the API; it has no payment integration. Creating a transfer only records a `PENDING` transfer.

## Repository map

- `database/schema.sql`: tables, ownership foreign key, money and status constraints, indexes.
- `database/sample_data.sql`: four customers, four recipients, ten transfers with varied dates and statuses.
- `database/queries.sql`: pending older than an hour; monthly amount and fees; customers with no transfers.
- `src/FeeCalculator.php`: parses amounts and calculates the fee in cents.
- `src/Api.php`: request validation, persistence, reads, cancellation, and listing.
- `public/index.php`, `public/router.php`: HTTP entry point and PHP development server routing.
- `tests/run.php`: fee and API checks using an isolated SQLite database.
- `mobile/lib/main.dart`: demo UI and cross-platform HTTP client; `mobile/web/`: browser entry files; `mobile/test/widget_test.dart`: amount and UI validation checks.
- `.github/workflows/ci.yml`: PHP checks, Docker/PostgreSQL smoke checks, Flutter checks, and a web build.

## Business rules and decisions

- Transfers are USD 10.00 to USD 1,000.00, with at most two decimal places.
- Fee is 3%, rounded half up to a cent, with a USD 2.00 minimum; total is amount plus fee.
- API fee calculations use integer cents. PostgreSQL `NUMERIC` constraints independently enforce the same rule.
- A recipient belongs to exactly one customer. The transfer table has a composite foreign key to prevent recording a transfer to another customer's recipient.
- New transfers start as `PENDING`. Only `PENDING` transfers may be cancelled; a repeat cancel returns HTTP 409.
- Monthly totals include all statuses. This is an assumption because the brief does not specify a status filter for that report.
- The API has no authentication or customer/recipient discovery endpoints. The mobile demo therefore offers names and IDs from the seed data only.
- The browser demo uses `http://localhost:7357` and calls the API at `http://localhost:8080`. The API permits cross-origin browser requests only from the configured `CORS_ALLOWED_ORIGIN`, which defaults to that local demo address. This is a local development setting, not an authorization control.

## Start and verify the service

From the repository root in PowerShell, with Docker Desktop running:

```powershell
Copy-Item .env.example .env
docker compose up --build -d
docker compose ps
curl.exe http://localhost:8080/health
```

Expected health response: `{"status":"ok"}`. PostgreSQL initializes the schema and sample data on a fresh Compose volume. `docker compose down -v` removes that local sample database volume; use it only when a reset is intended.

Run the backend tests and SQL reports:

```powershell
docker compose run --rm api php tests/run.php
docker compose exec db psql -U wiremit -d wiremit -v ON_ERROR_STOP=1 -f /opt/queries.sql
```

The automated endpoint tests use SQLite in memory and do not alter the PostgreSQL sample data. CI also starts the Compose services and checks live health and report SQL against PostgreSQL.

## API contract

Base URL on the host: `http://localhost:8080`.

| Method and path | Result |
| --- | --- |
| `GET /health` | `200 {"status":"ok"}` when database is reachable; `503` otherwise |
| `POST /transfers` | Validate and create a PENDING transfer; `201`, or `400` for invalid input, including a missing customer or a recipient owned by someone else |
| `GET /transfers/{id}` | One transfer; `404` when missing |
| `PATCH /transfers/{id}/cancel` | Cancel PENDING; `409` when it is already in another status |
| `GET /customers/{id}/transfers?status=PENDING` | Newest first; optional status filter; `404` when the customer does not exist |

Example create request in PowerShell:

```powershell
Invoke-RestMethod -Method Post -Uri http://localhost:8080/transfers -ContentType application/json -Body '{"customerId":1,"recipientId":1,"amount":"100.00"}'
```

Expected: status 201, amount `100.00`, fee `3.00`, total `103.00`, status `PENDING`. The response includes the new transfer ID. Use that ID for `GET /transfers/{id}` and `PATCH /transfers/{id}/cancel`.

## Mobile demo

Start the API first. For an Android emulator:

```powershell
cd mobile
flutter pub get
flutter run
```

For Chrome or Edge on the same computer, run from `mobile/`:

```powershell
flutter run -d web-server --web-hostname localhost --web-port 7357
```

Open `http://localhost:7357` in Chrome or Edge. On wide screens, the app is framed against a pale background so its header, form, and navigation read as one surface. The web app defaults to the host API address `http://localhost:8080`. Keep Docker Compose running while using the client.

The default API address is `http://10.0.2.2:8080`, the Android emulator route to the host computer. For a physical Android device on the same network, run with `--dart-define=API_BASE_URL=http://YOUR_COMPUTER_IP:8080`. The computer must accept connections on port 8080.

The **Send** screen chooses a sample sender and recipient, gives specific amount and field errors, and previews the cost. The **Transfers** screen loads the customer's newest transfers, refreshes, and confirms before cancelling a pending one. It shows loading, empty, success, and error states. Customer history responses are ignored if the selected customer changed while a request was in flight. The local HTTP setup permits cleartext traffic for this demo.

Run mobile checks from `mobile/`:

```powershell
flutter analyze
flutter test
```

## Presentation path

1. Start from the README and show health returning `ok`.
2. Explain the three tables and the composite customer/recipient foreign key.
3. Create a valid USD 100.00 transfer; show fee USD 3.00 and total USD 103.00.
4. Try USD 9.99 to show HTTP 400; cancel the valid transfer and repeat to show HTTP 409.
5. Run the three reports in `database/queries.sql`.
6. Open the Flutter client; create a transfer, inspect it in Transfers, and cancel it.
7. Explain the integer cent fee calculation as the key design decision. Discuss idempotency and authentication as the first improvements.

## Validation and limits

- PHP API and fee checks passed in this checkout: 13 passed, 0 failed; PHP syntax checks also passed.
- Flutter analysis reported no issues; its two tests and web build passed in this checkout.
- `docker compose config --quiet` passed. Docker built the API, PostgreSQL initialized the sample data, `/health` returned `ok`, and all three reports ran. A live USD 100.00 transfer was created and cancelled.
- An Android APK build was started but did not complete in the available local environment; an emulator/device run remains to be confirmed.
- The GitHub Actions workflow runs PHP, Docker/PostgreSQL, Flutter tests, and a Flutter web build on push and pull request. Both jobs passed with web support on the fourth remote run.
- A network timeout after `POST /transfers` leaves the result uncertain. A retry could create a duplicate because this version has no idempotency key. Before real use, add idempotency, authentication/authorization, HTTPS, and a payment provider/state transition service.

## Submission checkpoint

The practical requires a public GitHub, GitLab, or Bitbucket repository link, a visible commit history, and no pushes after its deadline. The public repository is [T3M-dev/wiremit-transfer-service](https://github.com/T3M-dev/wiremit-transfer-service). The candidate still needs to email its link before the deadline and rehearse the live presentation.
