USE hotel_management;
SET SESSION cte_max_recursion_depth = 100000;
INSERT INTO payments (booking_id, amount, method_payment, payment_date)
SELECT b.booking_id,
       ROUND(0.3*DATEDIFF(b.check_out,b.check_in)*t.base_price,2),
       ELT(1+FLOOR(RAND()*3),'cash','card','transfer'),
       DATE_SUB(b.check_in, INTERVAL 7 DAY)
FROM booking b
JOIN booking_rooms br ON br.booking_id=b.booking_id
JOIN rooms r ON r.room_num=br.room_num
JOIN type_room t ON t.type_id=r.type_id;

INSERT INTO payments (booking_id, amount, method_payment, payment_date)
SELECT b.booking_id,
       ROUND(0.7*DATEDIFF(b.check_out,b.check_in)*t.base_price,2),
       ELT(1+FLOOR(RAND()*3),'cash','card','transfer'),
       b.check_in
FROM booking b
JOIN booking_rooms br ON br.booking_id=b.booking_id
JOIN rooms r ON r.room_num=br.room_num
JOIN type_room t ON t.type_id=r.type_id;

INSERT INTO booking_services (booking_id, service_id, quantity, service_date)
SELECT booking_id, 1+FLOOR(RAND()*6), 1+FLOOR(RAND()*3), check_in
FROM booking WHERE booking_id MOD 2 = 0;
