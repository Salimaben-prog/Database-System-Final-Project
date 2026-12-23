INSERT INTO rooms (type_id, floor_num)
WITH RECURSIVE n AS (SELECT 1 AS i UNION ALL SELECT i+1 FROM n WHERE i<200)
SELECT 1 + (i MOD 4), 1 + (i MOD 10) FROM n;

INSERT INTO clients (cname, nationality, phone_number)
WITH RECURSIVE n AS (SELECT 1 AS i UNION ALL SELECT i+1 FROM n WHERE i<20000)
SELECT CONCAT('Client_', i),
       ELT(1+FLOOR(RAND()*6),'China','Italy','USA','France','Brazil','India'),
       CONCAT('1', LPAD(FLOOR(RAND()*1000000000),9,'0'))
FROM n;