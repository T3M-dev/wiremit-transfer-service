# Wiremit Transfers API

A small first version of a USD transfers service for Wiremit's Graduate Trainee engineering practical.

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
docker compose up --build
```

The API is available at `http://localhost:8080`. PostgreSQL is available inside the Compose network as `db:5432`; it is not published to the host by default.

The database applies `database/schema.sql` and `database/sample_data.sql` on first startup. To reset the sample database, run `docker compose down -v` and start it again. This removes the local Compose database volume.

## Run the tests

```powershell
docker compose run --rm api php tests/run.php
```

The endpoint tests use an isolated in-memory SQLite database, so they do not modify the sample PostgreSQL database.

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

GitHub Actions builds the API container and runs the automated tests on every push and pull request.

## What I would do next

- Add idempotency keys so a client retry cannot create a second transfer.
- Add authentication and authorization before exposing customer data.
- Add a payment provider integration and a controlled state transition service.
- Add structured request IDs, audit events and production-safe observability.
- Add pagination to customer transfer history.

## Presentation walkthrough

Start from a clean checkout with the commands above. Show `GET /health`, create a valid transfer, submit an invalid amount, cancel a pending transfer, try cancelling it again to show `409`, and run the three queries in `database/queries.sql`. Explain integer-cent fee calculation and the composite recipient/customer foreign key.
