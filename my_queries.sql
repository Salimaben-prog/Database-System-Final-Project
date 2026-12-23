USE hotel_management;

-- Q1: Is room N free between two dates?
    
SELECT booking.booking_id , booking.check_in,booking.check_out
FROM booking 
JOIN  booking_rooms on booking_rooms.booking_id = booking.booking_id
WHERE booking_rooms.room_num = 8
      AND check_in < '2030-03-05'
      AND check_out > '2030-03-01';
      
-- Q2: Which rooms of a given type are free between two dates?

SELECT count(*)
FROM rooms
WHERE type_id = 2
  AND NOT EXISTS (
        SELECT 1
        FROM booking_rooms
        JOIN booking ON booking.booking_id = booking_rooms.booking_id
        WHERE booking_rooms.room_num = rooms.room_num
          AND booking.check_in  < '2024-03-05'
          AND booking.check_out > '2024-03-01'
  );

-- Q3: What is the price per night of a given room_type on december 25?

SELECT type_room.type_name,
       type_room.base_price,
       COALESCE(seasonal_prices.price, type_room.base_price) AS price_per_night
FROM type_room 
LEFT JOIN seasonal_prices 
       ON seasonal_prices.type_id = type_room.type_id
      AND '2026-10-15' BETWEEN seasonal_prices.start_date AND seasonal_prices.end_date
;

-- Q4: What is the remaining balance for booking B after the deposit already paid?

WITH cost AS (
    SELECT b.booking_id,
           DATEDIFF(b.check_out, b.check_in) AS nights,
           COALESCE(sp.price, t.base_price)  AS nightly
    FROM booking b
    JOIN booking_rooms br ON br.booking_id = b.booking_id
    JOIN rooms r          ON r.room_num = br.room_num
    JOIN type_room t      ON t.type_id = r.type_id
    LEFT JOIN seasonal_prices sp
           ON sp.type_id = t.type_id
          AND b.check_in BETWEEN sp.start_date AND sp.end_date
    WHERE b.booking_id = 1
)
SELECT c.booking_id, c.nights, c.nightly,
       c.nights * c.nightly AS total_cost,
       COALESCE((SELECT SUM(p.amount) FROM payments p WHERE p.booking_id = c.booking_id), 0) AS paid,
       c.nights * c.nightly
         - COALESCE((SELECT SUM(p.amount) FROM payments p WHERE p.booking_id = c.booking_id), 0) AS remaining
FROM cost c;

-- Q5: What is the total cost of the services used by booking B?

SELECT bs.booking_id,
       SUM(bs.quantity * sd.service_price) AS services_total
FROM booking_services bs
JOIN service_details sd ON sd.service_id = bs.service_id
WHERE bs.booking_id = 1
GROUP BY bs.booking_id;

-- Q6: What is the total cLients ownes across two bookings of different room type?

WITH cost AS (
    SELECT b.client_id, b.booking_id, t.type_id,
           DATEDIFF(b.check_out, b.check_in) * COALESCE(sp.price, t.base_price) AS room_cost
    FROM booking b
    JOIN booking_rooms br ON br.booking_id = b.booking_id
    JOIN rooms r          ON r.room_num = br.room_num
    JOIN type_room t      ON t.type_id = r.type_id
    LEFT JOIN seasonal_prices sp
           ON sp.type_id = t.type_id
          AND b.check_in BETWEEN sp.start_date AND sp.end_date
)
SELECT c.client_id, cl.cname,
       COUNT(*)                AS bookings,
       COUNT(DISTINCT c.type_id) AS room_types,
       SUM(c.room_cost)        AS total_cost
FROM cost c
JOIN clients cl ON cl.client_id = c.client_id
GROUP BY c.client_id, cl.cname
HAVING COUNT(DISTINCT c.type_id) >= 2
ORDER BY total_cost DESC
LIMIT 3;

-- Q7: How much cheaper is a stay just before a season than during it?

SELECT t.type_name,
       3 * t.base_price                 AS cost_just_before,
       3 * sp.price                     AS cost_during,
       3 * (sp.price - t.base_price)    AS saving,
       ROUND((sp.price - t.base_price) / sp.price * 100, 1) AS percent_cheaper
FROM type_room t
JOIN seasonal_prices sp ON sp.type_id = t.type_id
WHERE sp.season_name = 'Christmas';

-- Q8: Total cost of a booking in a large room that uses only the pickup service?

SELECT b.booking_id, t.type_name,
       DATEDIFF(b.check_out, b.check_in) AS nights,
       DATEDIFF(b.check_out, b.check_in) * COALESCE(sp.price, t.base_price) AS room_cost,
       bs.quantity * sd.service_price AS pickup_cost,
       DATEDIFF(b.check_out, b.check_in) * COALESCE(sp.price, t.base_price)
         + bs.quantity * sd.service_price AS total_cost
FROM booking b
JOIN booking_rooms br ON br.booking_id = b.booking_id
JOIN rooms r          ON r.room_num = br.room_num
JOIN type_room t      ON t.type_id = r.type_id
LEFT JOIN seasonal_prices sp
       ON sp.type_id = t.type_id
      AND b.check_in BETWEEN sp.start_date AND sp.end_date
JOIN booking_services bs ON bs.booking_id = b.booking_id
JOIN service_details sd  ON sd.service_id = bs.service_id
                        AND sd.service_name = 'Airport pickup'
WHERE t.capacity = (SELECT MAX(capacity) FROM type_room)
  AND NOT EXISTS (
        SELECT 1
        FROM booking_services x
        JOIN service_details y ON y.service_id = x.service_id
        WHERE x.booking_id = b.booking_id
          AND y.service_name <> 'Airport pickup'
  )
LIMIT 5;

-- Q9: Which service has the highest total quantity used, and its revenue?

SELECT sd.service_name,
       SUM(bs.quantity)                    AS total_quantity,
       SUM(bs.quantity * sd.service_price) AS revenue
FROM booking_services bs
JOIN service_details sd ON sd.service_id = bs.service_id
GROUP BY sd.service_id, sd.service_name
ORDER BY total_quantity DESC
LIMIT 1;

-- Q10: Which room type earns the most, and how many nights was each booked?

SELECT t.type_name,
       SUM(DATEDIFF(b.check_out, b.check_in)) AS nights_booked,
       SUM(DATEDIFF(b.check_out, b.check_in) * COALESCE(sp.price, t.base_price)) AS room_revenue
FROM booking b
JOIN booking_rooms br ON br.booking_id = b.booking_id
JOIN rooms r          ON r.room_num = br.room_num
JOIN type_room t      ON t.type_id = r.type_id
LEFT JOIN seasonal_prices sp
       ON sp.type_id = t.type_id
      AND b.check_in BETWEEN sp.start_date AND sp.end_date
GROUP BY t.type_id, t.type_name
ORDER BY room_revenue DESC;


-- ============================================
-- VIEWS
-- ============================================

-- View 1: monthly revenue

CREATE OR REPLACE VIEW v_monthly_revenue AS
SELECT DATE_FORMAT(payment_date, '%Y-%m') AS month,
       SUM(amount) AS revenue,
       COUNT(*)    AS payments
FROM payments
GROUP BY DATE_FORMAT(payment_date, '%Y-%m');

SELECT * FROM v_monthly_revenue ORDER BY month DESC LIMIT 12;

-- View 2: full booking details (client, room, type, nights, cost)

CREATE OR REPLACE VIEW v_booking_details AS
SELECT b.booking_id,
       c.cname AS client,
       c.nationality,
       r.room_num,
       t.type_name,
       b.check_in,
       b.check_out,
       DATEDIFF(b.check_out, b.check_in) AS nights,
       COALESCE(sp.price, t.base_price)  AS nightly_price,
       DATEDIFF(b.check_out, b.check_in) * COALESCE(sp.price, t.base_price) AS room_cost
FROM booking b
JOIN clients c        ON c.client_id = b.client_id
JOIN booking_rooms br ON br.booking_id = b.booking_id
JOIN rooms r          ON r.room_num = br.room_num
JOIN type_room t      ON t.type_id = r.type_id
LEFT JOIN seasonal_prices sp
       ON sp.type_id = t.type_id
      AND b.check_in BETWEEN sp.start_date AND sp.end_date;

SELECT * FROM v_booking_details WHERE booking_id = 1;

SELECT type_name, SUM(room_cost) AS revenue
FROM v_booking_details
GROUP BY type_name
ORDER BY revenue DESC;




