# Hotel Management Database System

Database Systems course final project (MySQL).

## Contents
- `hotel_schema_fixed.sql`: creates the database and the 9 tables
- `block1_reference_data.sql` to `block4_payments_services.sql`: generate the data
  (20,000 clients, 200 rooms, 50,000 bookings, 100,000 payments, 25,000 services)
- `trigger_double_booking.sql`: trigger that rejects overlapping bookings of a room
- `my_queries.sql`: the 10 business queries and 2 views
- `performance_tests.sql`: EXPLAIN experiments with indexes
- `hotel_management_backup.sql`: full backup (schema, data, views, trigger, indexes)
- `ER_MODEL.mwb` and `ER_MODELpic.png`: MySQL Workbench model and diagram

## How to run
Option A: restore the full backup
1. Open MySQL Workbench and run `hotel_management_backup.sql`.

Option B: rebuild from scratch, in this order
1. `hotel_schema_fixed.sql`
2. `block1_reference_data.sql`, `block2_rooms_clients.sql`, `block3_bookings.sql`, `block4_payments_services.sql`
3. `trigger_double_booking.sql` (create it after loading the data, so the bulk inserts are not slowed down)
4. `my_queries.sql`
5. `performance_tests.sql` (the CREATE INDEX lines are commented out; run them to test the indexes)

Warning: `hotel_schema_fixed.sql` starts with `DROP SCHEMA`, which deletes an existing `hotel_management` database.

## Requirements
MySQL 8.0 or later and MySQL Workbench.
