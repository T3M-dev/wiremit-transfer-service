# Wiremit Transfers mobile demo

This Android Flutter client demonstrates the take-home transfer API with two screens:

- **Send:** choose a sample customer and recipient, enter USD 10–1,000, review the fee and total, and create a PENDING transfer.
- **Transfers:** view that customer's history, refresh it, and cancel a PENDING transfer.

The demo customer and recipient names match `../database/sample_data.sql` because the API does not have list endpoints for those records. No actual money is sent. See the [root README](../README.md#mobile-demo-android) for startup and connection instructions.
