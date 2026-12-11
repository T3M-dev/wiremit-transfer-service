# Wiremit Transfers mobile demo

This Flutter client runs in a browser or on Android and demonstrates the take-home transfer API with two screens:

- **Send:** choose a sample customer and recipient, enter USD 10–1,000, review the fee and total, and create a PENDING transfer.
- **Transfers:** view that customer's history, refresh it, and cancel a PENDING transfer.

The demo customer and recipient names match `../database/sample_data.sql` because the API does not have list endpoints for those records. No actual money is sent. See the [root README](../README.md#flutter-demo-browser-or-android) for startup and connection instructions.

For Chrome or Edge, start the API with Docker Compose and run `flutter run -d web-server --web-hostname localhost --web-port 7357` from this directory. Open `http://localhost:7357`. The browser uses `http://localhost:8080` for the API. For Android emulators, the default API address remains `http://10.0.2.2:8080`.
