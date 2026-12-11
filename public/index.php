<?php
declare(strict_types=1);

require_once __DIR__ . '/../src/FeeCalculator.php';
require_once __DIR__ . '/../src/Api.php';

use Wiremit\Transfers\Api;

$method = $_SERVER['REQUEST_METHOD'] ?? 'GET';
$origin = $_SERVER['HTTP_ORIGIN'] ?? '';
$allowedOrigin = getenv('CORS_ALLOWED_ORIGIN') ?: 'http://localhost:7357';
header('Vary: Origin');
if ($origin !== '' && $origin === $allowedOrigin) {
    header('Access-Control-Allow-Origin: ' . $allowedOrigin);
    header('Access-Control-Allow-Methods: GET, POST, PATCH');
    header('Access-Control-Allow-Headers: Content-Type');
}
if ($method === 'OPTIONS') {
    http_response_code($origin === $allowedOrigin ? 204 : 403);
    exit;
}

$db = null;
try {
    $dsn = getenv('DB_DSN') ?: 'pgsql:host=db;port=5432;dbname=wiremit';
    $user = getenv('DB_USER') ?: 'wiremit';
    $password = getenv('DB_PASSWORD') ?: '';
    $db = new PDO($dsn, $user, $password, [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
    ]);
} catch (Throwable $error) {
    $db = null;
}

$uriPath = parse_url($_SERVER['REQUEST_URI'] ?? '/', PHP_URL_PATH) ?: '/';
$query = $_GET;
$input = null;
if ($method === 'POST' || $method === 'PATCH') {
    $rawBody = file_get_contents('php://input');
    if ($rawBody !== false && $rawBody !== '') {
        $input = json_decode($rawBody, true);
        if (json_last_error() !== JSON_ERROR_NONE) {
            http_response_code(400);
            header('Content-Type: application/json');
            echo json_encode(['message' => 'Request body must contain valid JSON']);
            exit;
        }
    }
}

$result = Api::dispatch($db, $method, $uriPath, $query, $input);
http_response_code($result['status']);
header('Content-Type: application/json');
header('Cache-Control: no-store');
echo json_encode($result['body'], JSON_UNESCAPED_SLASHES);
