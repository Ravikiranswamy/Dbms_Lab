DROP DATABASE IF EXISTS sailors;
CREATE DATABASE sailors;
USE sailors;

-- ===============================
-- TABLE CREATION
-- ===============================

CREATE TABLE SAILORS (
    sid INT PRIMARY KEY,
    sname VARCHAR(50),
    rating INT,
    age INT
);

CREATE TABLE BOAT (
    bid INT PRIMARY KEY,
    bname VARCHAR(50),
    color VARCHAR(50)
);

CREATE TABLE RESERVES (
    sid INT,
    bid INT,
    date DATE,
    FOREIGN KEY (sid) REFERENCES SAILORS(sid),
    FOREIGN KEY (bid) REFERENCES BOAT(bid)
);

-- ===============================
-- DATA INSERTION
-- ===============================

INSERT INTO SAILORS VALUES
(1,'Albert',8,41),
(2,'Bob',9,45),
(3,'Charlie',9,49),
(4,'David',8,54),
(5,'Eve',7,59);

INSERT INTO BOAT VALUES
(101,'Boat1','Red'),
(102,'Boat2','Blue'),
(103,'Boat3','Green'),
(104,'Boat4','Yellow'),
(105,'Boat5','White');

INSERT INTO RESERVES VALUES
(1,101,'2023-01-01'),
(1,102,'2023-02-01'),
(1,103,'2023-03-01'),
(1,104,'2023-04-01'),
(1,105,'2023-05-01'),
(2,101,'2023-02-01'),
(3,101,'2023-03-01'),
(4,101,'2023-04-01'),
(5,101,'2023-05-01'),
(2,102,'2023-02-01'),
(3,103,'2023-03-01'),
(4,104,'2023-04-01'),
(5,105,'2023-05-01');

-- ===============================
-- QUERIES
-- ===============================

-- 1. Colours of boats reserved by Albert
SELECT DISTINCT b.color
FROM BOAT b
JOIN RESERVES r ON b.bid = r.bid
JOIN SAILORS s ON r.sid = s.sid
WHERE s.sname = 'Albert';

-- 2. Sailor IDs with rating >= 8 or reserved boat 103
SELECT DISTINCT s.sid
FROM SAILORS s
LEFT JOIN RESERVES r ON s.sid = r.sid
WHERE s.rating >= 8 OR r.bid = 103;

-- 3. Sailors who have not reserved boats containing 'storm'
SELECT s.sname
FROM SAILORS s
WHERE s.sid NOT IN (
    SELECT r.sid
    FROM RESERVES r
    JOIN BOAT b ON r.bid = b.bid
    WHERE b.bname LIKE '%storm%'
)
ORDER BY s.sname ASC;

-- 4. Sailors who have reserved all boats
SELECT s.sname
FROM SAILORS s
WHERE NOT EXISTS (
    SELECT b.bid
    FROM BOAT b
    WHERE NOT EXISTS (
        SELECT r.bid
        FROM RESERVES r
        WHERE r.sid = s.sid AND r.bid = b.bid
    )
);

-- 5. Oldest sailor
SELECT sname, age
FROM SAILORS
WHERE age = (SELECT MAX(age) FROM SAILORS);

-- 6. Boats reserved by at least 5 sailors aged >= 40
SELECT r.bid AS boat_id, AVG(s.age) AS avg_age
FROM RESERVES r
JOIN SAILORS s ON r.sid = s.sid
WHERE s.age >= 40
GROUP BY r.bid
HAVING COUNT(DISTINCT r.sid) >= 5;

-- ===============================
-- VIEW
-- ===============================

CREATE OR REPLACE VIEW ReservedBoatsByRating AS
SELECT DISTINCT
    s.sname AS sailor_name,
    b.bname AS boat_name,
    b.color
FROM SAILORS s
JOIN RESERVES r ON s.sid = r.sid
JOIN BOAT b ON r.bid = b.bid
WHERE s.rating = 8;

SELECT * FROM ReservedBoatsByRating;

-- ===============================
-- TRIGGER
-- ===============================

DELIMITER //

CREATE TRIGGER prevent_delete_active_reservations
BEFORE DELETE ON BOAT
FOR EACH ROW
BEGIN
    IF (SELECT COUNT(*) FROM RESERVES WHERE bid = OLD.bid) > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cannot delete a boat with active reservations';
    END IF;
END;
//
DELIMITER ;

-- Trigger check
DELETE FROM BOAT WHERE bid = 103;
