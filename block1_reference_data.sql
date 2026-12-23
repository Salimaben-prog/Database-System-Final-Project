USE hotel_management;
SET SESSION cte_max_recursion_depth = 100000;

INSERT INTO type_room (type_name, capacity, bed_size, base_price) VALUES
('Single',1,'Single',60.00), ('Double',2,'Queen',100.00),
('Family',4,'King',150.00), ('Suite',3,'King',250.00);

INSERT INTO service_details (service_name, service_price) VALUES
('Airport pickup',30.00), ('Spa',80.00), ('Breakfast',15.00),
('Laundry',10.00), ('Room cleaning',12.00), ('City tour',45.00);

INSERT INTO seasonal_prices (type_id, season_name, start_date, end_date, price)
SELECT type_id, 'Spring', '2026-03-01', '2026-05-31', ROUND(base_price*1.1,2) FROM type_room;
INSERT INTO seasonal_prices (type_id, season_name, start_date, end_date, price)
SELECT type_id, 'Summer', '2026-06-01', '2026-08-31', ROUND(base_price*1.3,2) FROM type_room;
INSERT INTO seasonal_prices (type_id, season_name, start_date, end_date, price)
SELECT type_id, 'Christmas', '2026-12-20', '2027-01-05', ROUND(base_price*1.5,2) FROM type_room;