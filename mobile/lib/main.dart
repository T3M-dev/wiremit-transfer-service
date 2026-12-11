import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

const apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: kIsWeb ? 'http://localhost:8080' : 'http://10.0.2.2:8080',
);

const brandGreen = Color(0xFF25C943);
const brandInk = Color(0xFF102C33);
const mutedInk = Color(0xFF52646A);
const softSurface = Color(0xFFF2F5F5);

void main() => runApp(const WiremitApp());

class DemoRecipient {
  const DemoRecipient(this.id, this.name);
  final int id;
  final String name;
}

class DemoCustomer {
  const DemoCustomer(this.id, this.name, this.recipients);
  final int id;
  final String name;
  final List<DemoRecipient> recipients;
}

const demoCustomers = [
  DemoCustomer(1, 'Tariro Moyo', [
    DemoRecipient(1, 'Rutendo Moyo'),
    DemoRecipient(2, 'Simba Moyo'),
  ]),
  DemoCustomer(2, 'Kundai Ncube', [DemoRecipient(3, 'Rudo Ncube')]),
  DemoCustomer(3, 'Nyasha Dube', [DemoRecipient(4, 'Tinashe Dube')]),
];

class Transfer {
  const Transfer({
    required this.id,
    required this.customerId,
    required this.recipientId,
    required this.amount,
    required this.fee,
    required this.total,
    required this.status,
    required this.createdAt,
  });

  factory Transfer.fromJson(Map<String, dynamic> json) => Transfer(
    id: json['id'] as int,
    customerId: json['customerId'] as int,
    recipientId: json['recipientId'] as int,
    amount: json['amount'] as String,
    fee: json['fee'] as String,
    total: json['total'] as String,
    status: json['status'] as String,
    createdAt: json['createdAt'] as String,
  );

  final int id;
  final int customerId;
  final int recipientId;
  final String amount;
  final String fee;
  final String total;
  final String status;
  final String createdAt;

  String get recipientName {
    for (final customer in demoCustomers) {
      for (final recipient in customer.recipients) {
        if (recipient.id == recipientId) return recipient.name;
      }
    }
    return 'Recipient #$recipientId';
  }
}

class ApiException implements Exception {
  const ApiException(this.message);
  final String message;
  @override
  String toString() => message;
}

class TransferApi {
  Future<Map<String, dynamic>> _request(
    String method,
    String path, [
    Map<String, dynamic>? body,
  ]) async {
    final client = http.Client();
    try {
      final request = http.Request(method, Uri.parse('$apiBaseUrl$path'));
      if (body != null) {
        request.headers['Content-Type'] = 'application/json';
        request.body = jsonEncode(body);
      }
      final streamed = await client
          .send(request)
          .timeout(const Duration(seconds: 10));
      final response = await http.Response.fromStream(
        streamed,
      ).timeout(const Duration(seconds: 10));
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const ApiException('The server returned an unexpected response.');
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw ApiException(
          decoded['message']?.toString() ??
              'Request failed (${response.statusCode}).',
        );
      }
      return decoded;
    } on ApiException {
      rethrow;
    } on http.ClientException {
      throw const ApiException(
        'Could not reach the API. Check the address and connection.',
      );
    } on TimeoutException {
      throw const ApiException(
        'The API took too long to respond. Please try again.',
      );
    } on FormatException {
      throw const ApiException('The server returned an unreadable response.');
    } finally {
      client.close();
    }
  }

  Future<Transfer> create(
    int customerId,
    int recipientId,
    String amount,
  ) async {
    final result = await _request('POST', '/transfers', {
      'customerId': customerId,
      'recipientId': recipientId,
      'amount': amount,
    });
    return Transfer.fromJson(result['transfer'] as Map<String, dynamic>);
  }

  Future<List<Transfer>> list(int customerId) async {
    final result = await _request('GET', '/customers/$customerId/transfers');
    return (result['transfers'] as List)
        .map((item) => Transfer.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Transfer> cancel(int id) async {
    final result = await _request('PATCH', '/transfers/$id/cancel');
    return Transfer.fromJson(result['transfer'] as Map<String, dynamic>);
  }
}

int? parseAmountCents(String value) {
  final trimmed = value.trim();
  if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(trimmed)) return null;
  final parts = trimmed.split('.');
  final whole = int.tryParse(parts[0]);
  if (whole == null) return null;
  final fraction = parts.length == 2 ? int.parse(parts[1].padRight(2, '0')) : 0;
  final cents = whole * 100 + fraction;
  return cents >= 1000 && cents <= 100000 ? cents : null;
}

String? amountValidationMessage(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) return 'Enter an amount.';
  if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(trimmed)) {
    return 'Use digits and up to two decimal places.';
  }
  if (parseAmountCents(trimmed) != null) return null;
  final whole = int.tryParse(trimmed.split('.').first);
  if (whole != null && whole < 10) return 'Minimum transfer is USD 10.00.';
  return 'Maximum transfer is USD 1,000.00.';
}

String money(int cents) => '\$${(cents / 100).toStringAsFixed(2)}';

class WiremitApp extends StatelessWidget {
  const WiremitApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Wiremit Transfers',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: brandGreen,
        primary: const Color(0xFF117C31),
        surface: Colors.white,
      ),
      scaffoldBackgroundColor: Colors.white,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: brandInk,
        surfaceTintColor: Colors.white,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: softSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFD7E0E2)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFF117C31), width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 17,
        ),
      ),
    ),
    home: const TransferHome(),
  );
}

class TransferHome extends StatefulWidget {
  const TransferHome({super.key});
  @override
  State<TransferHome> createState() => _TransferHomeState();
}

class _TransferHomeState extends State<TransferHome> {
  final api = TransferApi();
  final amount = TextEditingController();
  final formKey = GlobalKey<FormState>();
  DemoCustomer customer = demoCustomers.first;
  DemoRecipient recipient = demoCustomers.first.recipients.first;
  int tab = 0;
  bool submitting = false;
  bool loading = false;
  bool attemptedSubmit = false;
  int listRequest = 0;
  String? listError;
  String? submitError;
  String? customerError;
  String? recipientError;
  String? amountServerError;
  Transfer? lastCreated;
  List<Transfer> transfers = [];

  @override
  void dispose() {
    amount.dispose();
    super.dispose();
  }

  Future<void> loadTransfers() async {
    final requestedCustomer = customer.id;
    final requestId = ++listRequest;
    setState(() {
      loading = true;
      listError = null;
    });
    try {
      final result = await api.list(requestedCustomer);
      // Ignore stale responses after switching customers or starting a newer load.
      if (!mounted ||
          requestId != listRequest ||
          customer.id != requestedCustomer) {
        return;
      }
      setState(() => transfers = result);
    } catch (error) {
      if (!mounted ||
          requestId != listRequest ||
          customer.id != requestedCustomer) {
        return;
      }
      setState(() => listError = error.toString());
    } finally {
      if (mounted &&
          requestId == listRequest &&
          customer.id == requestedCustomer) {
        setState(() => loading = false);
      }
    }
  }

  Future<void> submit() async {
    setState(() => attemptedSubmit = true);
    if (!formKey.currentState!.validate() || submitting) return;
    FocusScope.of(context).unfocus();
    setState(() {
      submitting = true;
      submitError = null;
      customerError = null;
      recipientError = null;
      amountServerError = null;
    });
    try {
      final result = await api.create(
        customer.id,
        recipient.id,
        amount.text.trim(),
      );
      if (!mounted) return;
      setState(() {
        lastCreated = result;
        amount.clear();
        tab = 1;
        attemptedSubmit = false;
      });
      await loadTransfers();
    } catch (error) {
      if (!mounted) return;
      final message = error.toString();
      setState(() {
        if (message == 'Customer does not exist') {
          customerError = 'This customer is unavailable. Choose another.';
        } else if (message == 'Recipient does not belong to this customer') {
          recipientError = 'Choose a recipient saved by this customer.';
        } else if (message.startsWith('amount must')) {
          amountServerError = message;
        } else {
          submitError = message;
        }
      });
      if (amountServerError != null) formKey.currentState?.validate();
    } finally {
      if (mounted) setState(() => submitting = false);
    }
  }

  Future<void> cancel(Transfer transfer) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Cancel transfer #${transfer.id}?'),
        content: const Text('This pending transfer will be marked cancelled.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep transfer'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Cancel transfer'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await api.cancel(transfer.id);
      if (!mounted) return;
      if (lastCreated?.id == transfer.id) {
        setState(() => lastCreated = null);
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Transfer cancelled.')));
      await loadTransfers();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  void selectTab(int value) {
    setState(() => tab = value);
    if (value == 1) loadTransfers();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final shell = Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('wiremit', style: TextStyle(fontWeight: FontWeight.w900)),
            SizedBox(width: 10),
            Text('DEMO', style: TextStyle(fontSize: 11, letterSpacing: 1.4)),
          ],
        ),
        actions: [
          if (tab == 1)
            IconButton(
              tooltip: 'Refresh transfers',
              onPressed: loading ? null : loadTransfers,
              icon: const Icon(Icons.refresh),
            ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: tab == 0 ? buildSend() : buildActivity(),
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFDDF8E3),
        selectedIndex: tab,
        onDestinationSelected: selectTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.send_outlined),
            selectedIcon: Icon(Icons.send),
            label: 'Send',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Transfers',
          ),
        ],
      ),
    );

    if (size.width < 700) return shell;

    return ColoredBox(
      color: const Color(0xFFE9F1EF),
      child: Center(
        child: Container(
          width: 620,
          height: min(size.height - 40, 920),
          margin: const EdgeInsets.symmetric(vertical: 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFD1E1DB)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x240F2C33),
                blurRadius: 32,
                offset: Offset(0, 12),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: shell,
        ),
      ),
    );
  }

  Widget buildSend() {
    final cents = parseAmountCents(amount.text);
    final fee = cents == null ? null : max(200, (cents * 3 + 50) ~/ 100);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Create a transfer',
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w800,
                color: brandInk,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Preview the full cost before recording a pending USD transfer.',
              style: TextStyle(color: mutedInk),
            ),
            const SizedBox(height: 24),
            Card(
              elevation: 0,
              color: brandInk,
              child: const Padding(
                padding: EdgeInsets.all(20),
                child: Row(
                  children: [
                    Icon(Icons.shield_outlined, color: brandGreen, size: 30),
                    SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        'Demo mode\nChoose from sample customers. No payment is taken.',
                        style: TextStyle(color: Colors.white, height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Transfer details',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: brandInk,
              ),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<DemoCustomer>(
              initialValue: customer,
              decoration: InputDecoration(
                labelText: 'Sending as',
                errorText: customerError,
              ),
              items: demoCustomers
                  .map((c) => DropdownMenuItem(value: c, child: Text(c.name)))
                  .toList(),
              onChanged: submitting
                  ? null
                  : (value) {
                      if (value == null) return;
                      setState(() {
                        customer = value;
                        recipient = value.recipients.first;
                        lastCreated = null;
                        customerError = null;
                        recipientError = null;
                        transfers = [];
                        loading = false;
                        listRequest++;
                      });
                    },
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<DemoRecipient>(
              key: ValueKey(customer.id),
              initialValue: recipient,
              decoration: InputDecoration(
                labelText: 'Recipient',
                errorText: recipientError,
              ),
              items: customer.recipients
                  .map((r) => DropdownMenuItem(value: r, child: Text(r.name)))
                  .toList(),
              onChanged: submitting
                  ? null
                  : (value) {
                      if (value != null) {
                        setState(() {
                          recipient = value;
                          recipientError = null;
                        });
                      }
                    },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: amount,
              onChanged: (_) {
                setState(() => amountServerError = null);
                if (attemptedSubmit) formKey.currentState?.validate();
              },
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
              ],
              decoration: const InputDecoration(
                labelText: 'Amount',
                prefixText: 'USD ',
                helperText: 'Minimum 10.00 · Maximum 1,000.00',
              ),
              validator: (value) =>
                  amountServerError ?? amountValidationMessage(value ?? ''),
            ),
            const SizedBox(height: 22),
            Card(
              elevation: 0,
              color: softSurface,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Cost breakdown',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    _moneyRow(
                      'Transfer amount',
                      cents == null ? '—' : money(cents),
                    ),
                    const SizedBox(height: 8),
                    _moneyRow(
                      'Fee · 3% (minimum \$2)',
                      fee == null ? '—' : money(fee),
                    ),
                    const Divider(height: 24),
                    _moneyRow(
                      'Total to pay',
                      cents == null ? '—' : money(cents + fee!),
                      bold: true,
                    ),
                  ],
                ),
              ),
            ),
            if (submitError != null) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.error_outline,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      submitError!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: submitting ? null : submit,
              icon: submitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.arrow_forward),
              label: Text(
                submitting ? 'Creating transfer…' : 'Create pending transfer',
              ),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(54),
                backgroundColor: brandGreen,
                foregroundColor: brandInk,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Creating a transfer records it as PENDING. No payment is taken in this demo.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget buildActivity() => RefreshIndicator(
    onRefresh: loadTransfers,
    child: ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      children: [
        const Text(
          'Transfers',
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w800,
            color: brandInk,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'For ${customer.name} · newest first',
          style: const TextStyle(color: mutedInk),
        ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => selectTab(0),
            icon: const Icon(Icons.add),
            label: const Text('New transfer'),
          ),
        ),
        const SizedBox(height: 20),
        if (lastCreated != null)
          Card(
            elevation: 0,
            color: const Color(0xFFDDF8E3),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_outline,
                    color: Color(0xFF117C31),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Transfer #${lastCreated!.id} created. It is now PENDING.',
                      style: const TextStyle(color: brandInk),
                    ),
                  ),
                ],
              ),
            ),
          ),
        if (loading)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          ),
        if (listError != null) ...[
          Card(
            color: const Color(0xFFFFF1EE),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Could not load transfers: $listError',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: loadTransfers,
            child: const Text('Try again'),
          ),
        ],
        if (!loading && listError == null && transfers.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Center(
              child: Text('No transfers yet. Create one from the Send tab.'),
            ),
          ),
        if (!loading && listError == null)
          for (final transfer in transfers)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Card(
                elevation: 0,
                color: softSurface,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              transfer.recipientName,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Text(
                            '\$${transfer.total}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Text(
                            'Transfer #${transfer.id}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: mutedInk,
                            ),
                          ),
                          const Spacer(),
                          _statusBadge(transfer.status),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Amount \$${transfer.amount} + fee \$${transfer.fee}',
                      ),
                      if (transfer.status == 'PENDING') ...[
                        const SizedBox(height: 8),
                        TextButton.icon(
                          onPressed: () => cancel(transfer),
                          icon: const Icon(Icons.close),
                          label: const Text('Cancel transfer'),
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFF9B2C1F),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
      ],
    ),
  );

  Widget _statusBadge(String status) {
    final pending = status == 'PENDING';
    final failed = status == 'FAILED';
    final background = pending
        ? const Color(0xFFFFEFCB)
        : failed
        ? const Color(0xFFFFE1DB)
        : const Color(0xFFE0E8E8);
    final foreground = pending
        ? const Color(0xFF694600)
        : failed
        ? const Color(0xFF8B2419)
        : brandInk;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.5,
          color: foreground,
        ),
      ),
    );
  }

  Widget _moneyRow(String label, String value, {bool bold = false}) => Row(
    children: [
      Expanded(
        child: Text(
          label,
          style: TextStyle(
            fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
      ),
      Text(
        value,
        style: TextStyle(
          fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
          fontSize: bold ? 20 : 16,
        ),
      ),
    ],
  );
}
