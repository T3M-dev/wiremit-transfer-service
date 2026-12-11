# Submission checklist

This checklist follows the Wiremit Graduate Trainee practical. The [project guide](PROJECT_GUIDE.md) records implementation decisions and how to demonstrate the service.

## Before submission

- [x] Keep a visible commit history and exclude real credentials and customer data.
- [x] Explain the chosen backend focus and assumptions in the README.
- [x] Provide PostgreSQL schema, sample data, and all three reports.
- [x] Fix the fee calculation and test all five examples.
- [x] Implement the five API endpoints with validation and automated tests.
- [x] Provide Docker, Compose, environment example, and startup instructions.
- [x] Add GitHub Actions for push and pull request checks.
- [x] Confirm the live PostgreSQL/API smoke check and SQL reports pass.
- [x] Confirm Flutter analysis and tests pass in this checkout.
- [x] Publish the repository publicly and confirm GitHub Actions passes.
- [ ] Email the public repository link to hr@wiremit.com with subject `GT Practical: [Your full name]` before **Friday, 11 December 2026, 5:00 pm Harare time**. The candidate must send this email.
- [ ] Stop pushing changes after the deadline.

## Presentation rehearsal

- [ ] Start the service from a fresh checkout using the README.
- [ ] Create a transfer and explain the USD 100.00 → USD 3.00 fee → USD 103.00 total example.
- [ ] Show an invalid amount returning 400, then cancel a pending transfer and show a repeated cancel returning 409.
- [ ] Run all three SQL reports and explain the recipient ownership constraint.
- [ ] Demonstrate the mobile client if an Android emulator or device is available.
- [ ] Explain the integer cent fee calculation and one improvement, such as idempotency or authentication.
