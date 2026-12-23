USE hotel_management;

-- Performance experiments (indexes already created, do not run again)

-- Experiment 1: bookings in March 2024
-- CREATE INDEX idx_booking_checkin ON booking (check_in);
EXPLAIN SELECT COUNT(*) FROM booking
WHERE check_in BETWEEN '2024-03-01' AND '2024-03-31';

-- Experiment 2: payments on one date
-- CREATE INDEX idx_payments_date ON payments (payment_date);
EXPLAIN SELECT * FROM payments WHERE payment_date = '2024-03-03';

-- Experiment 3: clients from Italy (low selectivity)
-- CREATE INDEX idx_clients_nationality ON clients (nationality);
EXPLAIN SELECT * FROM clients WHERE nationality = 'Italy';