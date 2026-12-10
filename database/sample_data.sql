INSERT INTO customers (id, full_name, email, created_at) VALUES
    (1, 'Tariro Moyo', 'tariro@example.test', CURRENT_TIMESTAMP - INTERVAL '100 days'),
    (2, 'Kundai Ncube', 'kundai@example.test', CURRENT_TIMESTAMP - INTERVAL '80 days'),
    (3, 'Nyasha Dube', 'nyasha@example.test', CURRENT_TIMESTAMP - INTERVAL '40 days'),
    (4, 'Tendai Chikore', 'tendai@example.test', CURRENT_TIMESTAMP - INTERVAL '10 days');

INSERT INTO recipients (id, customer_id, full_name, phone_number) VALUES
    (1, 1, 'Rutendo Moyo', '+263771000001'),
    (2, 1, 'Simba Moyo', '+263771000002'),
    (3, 2, 'Rudo Ncube', '+263772000001'),
    (4, 3, 'Tinashe Dube', '+263773000001');

INSERT INTO transfers (id, customer_id, recipient_id, amount, fee, total, status, created_at) VALUES
    (1, 1, 1, 100.00, 3.00, 103.00, 'PENDING', CURRENT_TIMESTAMP - INTERVAL '2 hours'),
    (2, 1, 2, 50.00, 2.00, 52.00, 'PAID', CURRENT_TIMESTAMP - INTERVAL '20 days'),
    (3, 1, 1, 10.00, 2.00, 12.00, 'FAILED', CURRENT_TIMESTAMP - INTERVAL '35 days'),
    (4, 2, 3, 250.00, 7.50, 257.50, 'PAID', CURRENT_TIMESTAMP - INTERVAL '3 days'),
    (5, 2, 3, 75.00, 2.25, 77.25, 'PENDING', CURRENT_TIMESTAMP - INTERVAL '20 minutes'),
    (6, 2, 3, 120.00, 3.60, 123.60, 'CANCELLED', CURRENT_TIMESTAMP - INTERVAL '50 days'),
    (7, 3, 4, 1000.00, 30.00, 1030.00, 'PAID', CURRENT_TIMESTAMP - INTERVAL '5 days'),
    (8, 3, 4, 66.67, 2.00, 68.67, 'PENDING', CURRENT_TIMESTAMP - INTERVAL '3 hours'),
    (9, 3, 4, 90.00, 2.70, 92.70, 'FAILED', CURRENT_TIMESTAMP - INTERVAL '2 months'),
    (10, 1, 2, 200.00, 6.00, 206.00, 'PAID', CURRENT_TIMESTAMP - INTERVAL '1 day');

SELECT setval(pg_get_serial_sequence('customers', 'id'), (SELECT MAX(id) FROM customers));
SELECT setval(pg_get_serial_sequence('recipients', 'id'), (SELECT MAX(id) FROM recipients));
SELECT setval(pg_get_serial_sequence('transfers', 'id'), (SELECT MAX(id) FROM transfers));
