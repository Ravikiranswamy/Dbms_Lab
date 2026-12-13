DROP DATABASE IF EXISTS Order_processing;
CREATE DATABASE Order_processing;
USE Order_processing;

-- ===============================
-- TABLE CREATION
-- ===============================

CREATE TABLE Customer (
    cust INT PRIMARY KEY,
    cname VARCHAR(100),
    city VARCHAR(100)
);

CREATE TABLE Order_ (
    order_ INT PRIMARY KEY,
    odate DATE,
    cust INT,
    order_amt INT,
    FOREIGN KEY (cust) REFERENCES Customer(cust) ON DELETE CASCADE
);

CREATE TABLE Item (
    item INT PRIMARY KEY,
    unitprice INT
);

CREATE TABLE OrderItem (
    order_ INT,
    item INT,
    qty INT,
    FOREIGN KEY (order_) REFERENCES Order_(order_) ON DELETE CASCADE,
    FOREIGN KEY (item) REFERENCES Item(item) ON DELETE CASCADE
);

CREATE TABLE Warehouse (
    warehouse INT PRIMARY KEY,
    city VARCHAR(100)
);

CREATE TABLE Shipment (
    order_ INT,
    warehouse INT,
    ship_date DATE,
    FOREIGN KEY (order_) REFERENCES Order_(order_) ON DELETE CASCADE,
    FOREIGN KEY (warehouse) REFERENCES Warehouse(warehouse) ON DELETE CASCADE
);

-- ===============================
-- DATA INSERTION
-- ===============================

INSERT INTO Customer VALUES
(101,'Kumar','City1'),
(102,'Peter','City2'),
(103,'James','City3'),
(104,'Kevin','City4'),
(105,'Harry','City5');

INSERT INTO Order_ VALUES
(201,'2023-04-11',101,1567),
(202,'2023-04-12',102,2567),
(203,'2023-04-13',103,3567),
(204,'2023-04-14',104,4567),
(205,'2023-04-15',105,5567);

INSERT INTO Item VALUES
(1001,100),
(1002,200),
(1003,300),
(1004,400),
(1005,500);

INSERT INTO OrderItem VALUES
(201,1001,10),
(202,1002,11),
(203,1003,12),
(204,1004,13),
(205,1005,14);

INSERT INTO Warehouse VALUES
(1,'Wcity1'),
(2,'Wcity2'),
(3,'Wcity3'),
(4,'Wcity4'),
(5,'Wcity5');

INSERT INTO Shipment VALUES
(201,1,'2023-05-01'),
(202,2,'2023-05-02'),
(203,3,'2023-05-03'),
(204,4,'2023-05-04'),
(205,5,'2023-05-05');

-- ===============================
-- QUERIES
-- ===============================

-- 1. Orders shipped from Warehouse #2
SELECT order_, ship_date
FROM Shipment
WHERE warehouse = 2;

-- 2. Warehouses supplying orders to customer Kumar
SELECT o.order_, s.warehouse
FROM Order_ o
JOIN Shipment s ON o.order_ = s.order_
JOIN Customer c ON o.cust = c.cust
WHERE c.cname = 'Kumar';

-- 3. Customer-wise order count and average order amount
SELECT
    c.cname,
    COUNT(*) AS no_of_orders,
    AVG(o.order_amt) AS avg_order_amt
FROM Customer c
JOIN Order_ o ON c.cust = o.cust
GROUP BY c.cname;

-- 4. Delete all orders for customer Kumar
DELETE FROM Order_
WHERE cust = (SELECT cust FROM Customer WHERE cname='Kumar');

-- 5. Item with maximum unit price
SELECT item, unitprice
FROM Item
WHERE unitprice = (SELECT MAX(unitprice) FROM Item);

-- ===============================
-- TRIGGER
-- ===============================

DELIMITER //

CREATE TRIGGER update_order_amount
BEFORE INSERT ON OrderItem
FOR EACH ROW
BEGIN
    UPDATE Order_
    SET order_amt = NEW.qty * (SELECT unitprice FROM Item WHERE item = NEW.item)
    WHERE order_ = NEW.order_;
END;
//
DELIMITER ;

-- Trigger check
INSERT INTO Item VALUES (1006,600);
INSERT INTO Order_ VALUES (206,'2023-04-16',102,NULL);
INSERT INTO OrderItem VALUES (206,1006,5);

-- ===============================
-- VIEW
-- ===============================

CREATE OR REPLACE VIEW OrdersFromWarehouse5 AS
SELECT order_, ship_date
FROM Shipment
WHERE warehouse = 5;

SELECT * FROM OrdersFromWarehouse5;
