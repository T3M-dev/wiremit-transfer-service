# Wiremit Transfers API

A small first version of a USD transfers service for Wiremit's Graduate Trainee engineering practical.

See [PROJECT_GUIDE.md](PROJECT_GUIDE.md) for the complete project map, decisions, API contract, demo steps, validation evidence, and remaining work.
Use the [submission checklist](SUBMISSION_CHECKLIST.md) to track the deadline and presentation rehearsal.
Development skills copied into this repository are listed in [SKILLS.md](SKILLS.md).

## Scope and focus

This submission focuses on backend API design, data integrity and repeatable local setup. It uses PHP 8.3, PDO and PostgreSQL. I chose this focus because my current work involves PHP APIs and mobile applications; I kept the practical's required transfer flow small enough to explain end to end.

## Assumptions

- Monetary values are accepted and stored to two decimal places. The API converts amounts to integer cents before calculating fees to avoid floating point errors.
- The fee is 3% rounded half up to the nearest cent, with a USD 2.00 minimum. The customer total is amount plus fee.
- This first version records transfers as `PENDING`; it does not connect to a payment rail.
- Monthly customer totals include transfers in every status because the brief does not ask to filter by status.
- `customerId` and `recipientId` must be positive integer JSON values. A recipient must belong to the customer making the transfer.

## Start the service

Requirements: Docker Desktop with Docker Compose.

```powershell
Copy-Item .env.example .env
docker compose up --build -d
```

The API is available at `http://localhost:8080`. PostgreSQL is available inside the Compose network as `db:5432`; it is not published to the host by default. Check startup with `docker compose ps` and `curl.exe http://localhost:8080/health`. To stop the services, run `docker compose down`.

The database applies `database/schema.sql` and `database/sample_data.sql` on first startup. To reset the sample database, run `docker compose down -v` and start it again. This removes the local Compose database volume.

## Run the tests

```powershell
docker compose run --rm api php tests/run.php
```

The endpoint tests use an isolated in-memory SQLite database, so they do not modify the sample PostgreSQL database.

## Flutter demo (browser or Android)

The two-screen Flutter client in `mobile/` creates transfers and shows the selected sample customer's transfer history. It can cancel a PENDING transfer. It uses the sample customers and recipients from `database/sample_data.sql`; the API does not provide customer or recipient list endpoints. This is a demo client, with no authentication or payment processing.

Start the API with Docker Compose first. For an Android emulator, run:

```powershell
cd mobile
flutter pub get
flutter run
```

For a browser demo, run this from `mobile/` instead:

```powershell
flutter run -d web-server --web-hostname localhost --web-port 7357
```

Open `http://localhost:7357` in Chrome or Edge. The browser demo uses `http://localhost:8080` for the API; Compose allows requests from the Flutter development server at `http://localhost:7357`.

The emulator uses `http://10.0.2.2:8080` to reach the API on your computer. For a physical Android phone on the same Wi-Fi network, use your computer's LAN IP:

```powershell
flutter run --dart-define=API_BASE_URL=http://YOUR_COMPUTER_IP:8080
```

The phone must be able to reach port 8080 on your computer. The Android demo permits cleartext HTTP for local development; use HTTPS and authentication before any real deployment. Run `flutter analyze` and `flutter test` from `mobile/` to check the client.

## API examples

Create a transfer:

```http
POST /transfers
Content-Type: application/json

{"customerId": 1, "recipientId": 1, "amount": "100.00"}
```

Expected fee: USD 3.00. Expected total: USD 103.00. The response is `201 Created` with the transfer in `PENDING` status.

Other endpoints:

- `GET /health`
- `GET /transfers/{id}`
- `PATCH /transfers/{id}/cancel`
- `GET /customers/{id}/transfers?status=PENDING`

## SQL exercises

Run the three requested reporting queries in `database/queries.sql` against the Compose PostgreSQL database, for example:

```powershell
docker compose exec db psql -U wiremit -d wiremit -f /opt/queries.sql
```

The same command runs all three queries.

## CI

GitHub Actions builds the API container and runs the PHP and Flutter checks on every push and pull request.

## What I would do next

- Add idempotency keys so a client retry cannot create a second transfer.
- Add authentication and authorization before exposing customer data.
- Add a payment provider integration and a controlled state transition service.
- Add structured request IDs, audit events and production-safe observability.
- Add pagination to customer transfer history.

## Presentation walkthrough

Start from a clean checkout with the commands above. Show `GET /health`, create a valid transfer, submit an invalid amount, cancel a pending transfer, try cancelling it again to show `409`, and run the three queries in `database/queries.sql`. Then use the mobile app to create a transfer and view its PENDING status. Explain integer-cent fee calculation and the composite recipient/customer foreign key.
