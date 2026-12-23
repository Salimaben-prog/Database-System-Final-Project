
USE hotel_management;
DROP TRIGGER IF EXISTS trg_prevent_double_booking;
DELIMITER $$
CREATE TRIGGER trg_prevent_double_booking
BEFORE INSERT ON booking_rooms
FOR EACH ROW
BEGIN
    DECLARE conflicts INT;
    SELECT COUNT(*) INTO conflicts
    FROM booking_rooms br
    JOIN booking b  ON b.booking_id  = br.booking_id
    JOIN booking nb ON nb.booking_id = NEW.booking_id
    WHERE br.room_num = NEW.room_num
      AND b.check_in  < nb.check_out
      AND b.check_out > nb.check_in;
    IF conflicts > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Room already booked for these dates';
    END IF;
END$$
DELIMITER ;

