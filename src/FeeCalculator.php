<?php
declare(strict_types=1);

namespace Wiremit\Transfers;

final class FeeCalculator
{
    public const MINIMUM_AMOUNT_CENTS = 1000;
    public const MAXIMUM_AMOUNT_CENTS = 100000;
    public const MINIMUM_FEE_CENTS = 200;

    /** Convert a JSON number/string to integer cents without float arithmetic. */
    public static function parseAmountCents($amount): ?int
    {
        if (!is_string($amount) && !is_int($amount) && !is_float($amount)) {
            return null;
        }

        $raw = trim((string) $amount);
        if (strlen($raw) > 12 || !preg_match('/^(0|[1-9][0-9]*)(?:\.([0-9]{1,2}))?$/', $raw, $parts)) {
            return null;
        }

        $whole = (int) $parts[1];
        $fraction = isset($parts[2]) ? (int) str_pad($parts[2], 2, '0') : 0;
        $cents = ($whole * 100) + $fraction;

        return $cents >= self::MINIMUM_AMOUNT_CENTS && $cents <= self::MAXIMUM_AMOUNT_CENTS
            ? $cents
            : null;
    }

    /** 3% rounded half up to a cent, with a USD 2.00 minimum. */
    public static function calculateFeeCents(int $amountCents): int
    {
        // Adding half the divisor implements half-up rounding using integer cents.
        $percentageFeeCents = intdiv(($amountCents * 3) + 50, 100);
        return max(self::MINIMUM_FEE_CENTS, $percentageFeeCents);
    }

    public static function formatCents(int $cents): string
    {
        return intdiv($cents, 100) . '.' . str_pad((string) ($cents % 100), 2, '0', STR_PAD_LEFT);
    }
}
