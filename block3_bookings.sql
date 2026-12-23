USE hotel_management;
SET SESSION cte_max_recursion_depth = 100000;

INSERT INTO booking (check_in, check_out, client_id)
WITH RECURSIVE n AS (SELECT 1 AS i UNION ALL SELECT i+1 FROM n WHERE i<50000)
SELECT d, DATE_ADD(d, INTERVAL 1+FLOOR(RAND()*7) DAY), 1+FLOOR(RAND()*20000)
FROM (SELECT i, DATE_ADD('2022-01-01', INTERVAL FLOOR((i-1)/200)*8 DAY) AS d FROM n) x;

-- Link each booking to a room by position (works even if room numbers have gaps)
INSERT INTO booking_rooms (booking_id, room_num)
SELECT b.booking_id, r.room_num
FROM (SELECT booking_id, ROW_NUMBER() OVER (ORDER BY booking_id) AS rn FROM booking) b
JOIN (SELECT room_num, ROW_NUMBER() OVER (ORDER BY room_num) AS rk FROM rooms) r
  ON r.rk = 1 + ((b.rn - 1) MOD 200);