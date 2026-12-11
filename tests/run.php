<?php
declare(strict_types=1);

require_once __DIR__ . '/../src/FeeCalculator.php';
require_once __DIR__ . '/../src/Api.php';

use Wiremit\Transfers\Api;
use Wiremit\Transfers\FeeCalculator;

$passed = 0;
$failed = 0;

function check(string $name, callable $test): void
{
    global $passed, $failed;
    try {
        $test();
        $passed++;
        echo "PASS $name\n";
    } catch (Throwable $error) {
        $failed++;
        fwrite(STDERR, "FAIL $name: {$error->getMessage()}\n");
    }
}

function same($expected, $actual, string $message = ''): void
{
    if ($expected !== $actual) {
        throw new RuntimeException($message ?: 'Expected ' . var_export($expected, true) . ', got ' . var_export($actual, true));
    }
}

function database(): PDO
{
    $db = new PDO('sqlite::memory:', null, null, [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
    ]);
    $db->exec('PRAGMA foreign_keys = ON');
    $db->exec('CREATE TABLE customers (id INTEGER PRIMARY KEY, full_name TEXT NOT NULL, email TEXT NOT NULL UNIQUE)');
    $db->exec('CREATE TABLE recipients (id INTEGER PRIMARY KEY, customer_id INTEGER NOT NULL REFERENCES customers(id), full_name TEXT NOT NULL, phone_number TEXT NOT NULL, UNIQUE(customer_id, id))');
    $db->exec("CREATE TABLE transfers (id INTEGER PRIMARY KEY AUTOINCREMENT, customer_id INTEGER NOT NULL REFERENCES customers(id), recipient_id INTEGER NOT NULL, amount NUMERIC NOT NULL, fee NUMERIC NOT NULL, total NUMERIC NOT NULL, status TEXT NOT NULL CHECK(status IN ('PENDING','PAID','FAILED','CANCELLED')), created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP, FOREIGN KEY(customer_id, recipient_id) REFERENCES recipients(customer_id, id))");
    $db->exec("INSERT INTO customers (id, full_name, email) VALUES (1, 'Alex Moyo', 'alex@example.test'), (2, 'Rudo Ncube', 'rudo@example.test')");
    $db->exec("INSERT INTO recipients (id, customer_id, full_name, phone_number) VALUES (1, 1, 'Tariro Moyo', '+263771000001'), (2, 2, 'Kundai Ncube', '+263772000001')");
    return $db;
}

check('fee calculation matches all required examples', function (): void {
    $examples = [
        '10.00' => '2.00',
        '50.00' => '2.00',
        '66.67' => '2.00',
        '100.00' => '3.00',
        '1000.00' => '30.00',
    ];
    foreach ($examples as $amount => $expectedFee) {
        $cents = FeeCalculator::parseAmountCents($amount);
        same($expectedFee, FeeCalculator::formatCents(FeeCalculator::calculateFeeCents($cents)));
    }
});

check('GET /health reports a reachable database', function (): void {
    $result = Api::dispatch(database(), 'GET', '/health', [], null);
    same(200, $result['status']);
    same(['status' => 'ok'], $result['body']);
});

check('GET /health reports database unavailability', function (): void {
    $result = Api::dispatch(null, 'GET', '/health', [], null);
    same(503, $result['status']);
    same('error', $result['body']['status']);
});
check('POST /transfers creates a pending transfer with calculated fee and total', function (): void {
    $result = Api::dispatch(database(), 'POST', '/transfers', [], [
        'customerId' => 1,
        'recipientId' => 1,
        'amount' => '100.00',
    ]);
    same(201, $result['status']);
    same('3.00', $result['body']['transfer']['fee']);
    same('103.00', $result['body']['transfer']['total']);
    same('PENDING', $result['body']['transfer']['status']);
});

check('POST /transfers rejects an amount outside the allowed range', function (): void {
    $db = database();
    $result = Api::dispatch($db, 'POST', '/transfers', [], [
        'customerId' => 1,
        'recipientId' => 1,
        'amount' => '9.99',
    ]);
    same(400, $result['status']);
    same(0, (int) $db->query('SELECT COUNT(*) FROM transfers')->fetchColumn());
});

check('POST /transfers rejects a customer that does not exist', function (): void {
    $db = database();
    $result = Api::dispatch($db, 'POST', '/transfers', [], [
        'customerId' => 999,
        'recipientId' => 1,
        'amount' => '100.00',
    ]);
    same(400, $result['status']);
    same('Customer does not exist', $result['body']['message']);
    same(0, (int) $db->query('SELECT COUNT(*) FROM transfers')->fetchColumn());
});

check('POST /transfers rejects amounts above the maximum and excess decimal places', function (): void {
    foreach (['1000.01', '10.001'] as $amount) {
        $result = Api::dispatch(database(), 'POST', '/transfers', [], [
            'customerId' => 1,
            'recipientId' => 1,
            'amount' => $amount,
        ]);
        same(400, $result['status']);
    }
});
check('POST /transfers rejects a recipient belonging to another customer', function (): void {
    $result = Api::dispatch(database(), 'POST', '/transfers', [], [
        'customerId' => 1,
        'recipientId' => 2,
        'amount' => '20.00',
    ]);
    same(400, $result['status']);
});

check('GET /transfers/{id} returns the created transfer and 404 for a missing one', function (): void {
    $db = database();
    $created = Api::dispatch($db, 'POST', '/transfers', [], [
        'customerId' => 1,
        'recipientId' => 1,
        'amount' => '50.00',
    ]);
    $id = $created['body']['transfer']['id'];
    same(200, Api::dispatch($db, 'GET', '/transfers/' . $id, [], null)['status']);
    same(404, Api::dispatch($db, 'GET', '/transfers/999', [], null)['status']);
});

check('PATCH /transfers/{id}/cancel changes pending to cancelled and rejects a second cancel', function (): void {
    $db = database();
    $created = Api::dispatch($db, 'POST', '/transfers', [], [
        'customerId' => 1,
        'recipientId' => 1,
        'amount' => '20.00',
    ]);
    $id = $created['body']['transfer']['id'];
    $cancelled = Api::dispatch($db, 'PATCH', '/transfers/' . $id . '/cancel', [], null);
    same(200, $cancelled['status']);
    same('CANCELLED', $cancelled['body']['transfer']['status']);
    same(409, Api::dispatch($db, 'PATCH', '/transfers/' . $id . '/cancel', [], null)['status']);
});

check('GET /customers/{id}/transfers rejects an unknown status filter', function (): void {
    $result = Api::dispatch(database(), 'GET', '/customers/1/transfers', ['status' => 'UNKNOWN'], null);
    same(400, $result['status']);
});

check('GET /customers/{id}/transfers returns 404 for a missing customer', function (): void {
    $result = Api::dispatch(database(), 'GET', '/customers/999/transfers', [], null);
    same(404, $result['status']);
    same('Customer not found', $result['body']['message']);
});
check('GET /customers/{id}/transfers applies a status filter', function (): void {
    $db = database();
    Api::dispatch($db, 'POST', '/transfers', [], [
        'customerId' => 1,
        'recipientId' => 1,
        'amount' => '20.00',
    ]);
    $result = Api::dispatch($db, 'GET', '/customers/1/transfers', ['status' => 'PENDING'], null);
    same(200, $result['status']);
    same(1, count($result['body']['transfers']));
    same('PENDING', $result['body']['transfers'][0]['status']);
});

echo "\n{$passed} passed, {$failed} failed\n";
exit($failed === 0 ? 0 : 1);
