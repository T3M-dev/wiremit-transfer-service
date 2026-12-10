<?php
declare(strict_types=1);

namespace Wiremit\Transfers;

use PDO;
use PDOException;
use Throwable;

final class Api
{
    private const STATUSES = ['PENDING', 'PAID', 'FAILED', 'CANCELLED'];

    /** @return array{status:int,body:array} */
    public static function dispatch(?PDO $db, string $method, string $path, array $query, $input): array
    {
        if ($method === 'GET' && $path === '/health') {
            if ($db === null) {
                return self::response(503, ['status' => 'error', 'message' => 'Database unavailable']);
            }
            try {
                $db->query('SELECT 1');
                return self::response(200, ['status' => 'ok']);
            } catch (Throwable $error) {
                return self::response(503, ['status' => 'error', 'message' => 'Database unavailable']);
            }
        }

        if ($db === null) {
            return self::response(503, ['message' => 'Database unavailable']);
        }

        try {
            if ($method === 'POST' && $path === '/transfers') {
                return self::createTransfer($db, $input);
            }

            if ($method === 'GET' && preg_match('#^/transfers/([1-9][0-9]*)$#', $path, $match)) {
                return self::getTransfer($db, (int) $match[1]);
            }

            if ($method === 'PATCH' && preg_match('#^/transfers/([1-9][0-9]*)/cancel$#', $path, $match)) {
                return self::cancelTransfer($db, (int) $match[1]);
            }

            if ($method === 'GET' && preg_match('#^/customers/([1-9][0-9]*)/transfers$#', $path, $match)) {
                return self::listCustomerTransfers($db, (int) $match[1], $query);
            }

            return self::response(404, ['message' => 'Endpoint not found']);
        } catch (PDOException $error) {
            return self::response(500, ['message' => 'The request could not be completed']);
        } catch (Throwable $error) {
            return self::response(500, ['message' => 'The request could not be completed']);
        }
    }

    private static function createTransfer(PDO $db, $input): array
    {
        if (!is_array($input)) {
            return self::response(400, ['message' => 'Request body must be a JSON object']);
        }

        $customerId = self::positiveInteger($input['customerId'] ?? null);
        $recipientId = self::positiveInteger($input['recipientId'] ?? null);
        $amountCents = FeeCalculator::parseAmountCents($input['amount'] ?? null);

        if ($customerId === null || $recipientId === null) {
            return self::response(400, ['message' => 'customerId and recipientId must be positive integers']);
        }
        if ($amountCents === null) {
            return self::response(400, ['message' => 'amount must be between USD 10.00 and USD 1,000.00 with at most two decimal places']);
        }

        $customer = $db->prepare('SELECT id FROM customers WHERE id = :id');
        $customer->execute(['id' => $customerId]);
        if ($customer->fetchColumn() === false) {
            return self::response(400, ['message' => 'Customer does not exist']);
        }

        $recipient = $db->prepare('SELECT id FROM recipients WHERE id = :recipient_id AND customer_id = :customer_id');
        $recipient->execute(['recipient_id' => $recipientId, 'customer_id' => $customerId]);
        if ($recipient->fetchColumn() === false) {
            return self::response(400, ['message' => 'Recipient does not belong to this customer']);
        }

        $feeCents = FeeCalculator::calculateFeeCents($amountCents);
        $insert = $db->prepare(
            'INSERT INTO transfers (customer_id, recipient_id, amount, fee, total, status)
             VALUES (:customer_id, :recipient_id, :amount, :fee, :total, \'PENDING\')'
        );
        $insert->execute([
            'customer_id' => $customerId,
            'recipient_id' => $recipientId,
            'amount' => FeeCalculator::formatCents($amountCents),
            'fee' => FeeCalculator::formatCents($feeCents),
            'total' => FeeCalculator::formatCents($amountCents + $feeCents),
        ]);

        $id = $db->getAttribute(PDO::ATTR_DRIVER_NAME) === 'pgsql'
            ? (int) $db->query("SELECT currval(pg_get_serial_sequence('transfers', 'id'))")->fetchColumn()
            : (int) $db->lastInsertId();
        $created = self::getTransfer($db, $id);
        return self::response(201, $created['body']);
    }

    private static function getTransfer(PDO $db, int $id): array
    {
        $statement = $db->prepare('SELECT id, customer_id, recipient_id, amount, fee, total, status, created_at FROM transfers WHERE id = :id');
        $statement->execute(['id' => $id]);
        $row = $statement->fetch(PDO::FETCH_ASSOC);
        return $row === false
            ? self::response(404, ['message' => 'Transfer not found'])
            : self::response(200, ['transfer' => self::transfer($row)]);
    }

    private static function cancelTransfer(PDO $db, int $id): array
    {
        $find = $db->prepare('SELECT id, status FROM transfers WHERE id = :id');
        $find->execute(['id' => $id]);
        $existing = $find->fetch(PDO::FETCH_ASSOC);
        if ($existing === false) {
            return self::response(404, ['message' => 'Transfer not found']);
        }
        if ($existing['status'] !== 'PENDING') {
            return self::response(409, ['message' => 'Only PENDING transfers can be cancelled']);
        }

        $update = $db->prepare("UPDATE transfers SET status = 'CANCELLED' WHERE id = :id AND status = 'PENDING'");
        $update->execute(['id' => $id]);
        if ($update->rowCount() !== 1) {
            return self::response(409, ['message' => 'Only PENDING transfers can be cancelled']);
        }

        return self::getTransfer($db, $id);
    }

    private static function listCustomerTransfers(PDO $db, int $customerId, array $query): array
    {
        $customer = $db->prepare('SELECT id FROM customers WHERE id = :id');
        $customer->execute(['id' => $customerId]);
        if ($customer->fetchColumn() === false) {
            return self::response(404, ['message' => 'Customer not found']);
        }

        $status = $query['status'] ?? null;
        if ($status !== null && !in_array(strtoupper((string) $status), self::STATUSES, true)) {
            return self::response(400, ['message' => 'status must be PENDING, PAID, FAILED or CANCELLED']);
        }

        if ($status === null) {
            $statement = $db->prepare('SELECT id, customer_id, recipient_id, amount, fee, total, status, created_at FROM transfers WHERE customer_id = :customer_id ORDER BY created_at DESC, id DESC');
            $statement->execute(['customer_id' => $customerId]);
        } else {
            $statement = $db->prepare('SELECT id, customer_id, recipient_id, amount, fee, total, status, created_at FROM transfers WHERE customer_id = :customer_id AND status = :status ORDER BY created_at DESC, id DESC');
            $statement->execute(['customer_id' => $customerId, 'status' => strtoupper((string) $status)]);
        }

        $rows = array_map([self::class, 'transfer'], $statement->fetchAll(PDO::FETCH_ASSOC));
        return self::response(200, ['transfers' => $rows]);
    }

    private static function positiveInteger($value): ?int
    {
        if (!is_int($value) && !(is_string($value) && preg_match('/^[1-9][0-9]*$/', $value))) {
            return null;
        }
        $integer = filter_var($value, FILTER_VALIDATE_INT, ['options' => ['min_range' => 1]]);
        return $integer === false ? null : $integer;
    }

    private static function transfer(array $row): array
    {
        return [
            'id' => (int) $row['id'],
            'customerId' => (int) $row['customer_id'],
            'recipientId' => (int) $row['recipient_id'],
            'amount' => number_format((float) $row['amount'], 2, '.', ''),
            'fee' => number_format((float) $row['fee'], 2, '.', ''),
            'total' => number_format((float) $row['total'], 2, '.', ''),
            'status' => $row['status'],
            'createdAt' => $row['created_at'],
        ];
    }

    private static function response(int $status, array $body): array
    {
        return ['status' => $status, 'body' => $body];
    }
}
