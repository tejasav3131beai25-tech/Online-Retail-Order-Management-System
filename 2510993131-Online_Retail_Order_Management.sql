
DROP DATABASE IF EXISTS OnlineRetailDB;
CREATE DATABASE OnlineRetailDB;
USE OnlineRetailDB;



CREATE TABLE Customer (
 CustomerID BIGINT AUTO_INCREMENT PRIMARY KEY,
 UserID VARCHAR(50) NOT NULL UNIQUE, PasswordHash VARCHAR(255) NOT NULL,
 FirstName VARCHAR(80) NOT NULL, LastName VARCHAR(80) NOT NULL,
 Email VARCHAR(254) NOT NULL UNIQUE,
 RegistrationDate TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
 CustomerStatus VARCHAR(10) NOT NULL,
 CHECK (CustomerStatus IN ('Active','Blocked','Inactive'))
) ENGINE=InnoDB;

CREATE TABLE CustomerPhone (
 CustomerID BIGINT NOT NULL, PhoneNumber VARCHAR(25) NOT NULL,
 PRIMARY KEY (CustomerID,PhoneNumber),
 FOREIGN KEY (CustomerID) REFERENCES Customer(CustomerID) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE BankAccount (
 AccountID BIGINT AUTO_INCREMENT PRIMARY KEY, CustomerID BIGINT NOT NULL,
 AccountNumber VARCHAR(34) NOT NULL UNIQUE, BankName VARCHAR(120) NOT NULL,
 AccountType VARCHAR(20) NOT NULL, AccountStatus VARCHAR(12) NOT NULL,
 CHECK (AccountStatus IN ('Active','Inactive','Closed')),
 FOREIGN KEY (CustomerID) REFERENCES Customer(CustomerID)
) ENGINE=InnoDB;

CREATE TABLE Address (
 AddressID BIGINT AUTO_INCREMENT PRIMARY KEY, CustomerID BIGINT NOT NULL,
 AddressLine1 VARCHAR(200) NOT NULL, AddressLine2 VARCHAR(200),
 City VARCHAR(100) NOT NULL, State VARCHAR(100) NOT NULL,
 PINCode VARCHAR(12) NOT NULL, AddressType VARCHAR(10) NOT NULL,
 IsDefault BOOLEAN NOT NULL DEFAULT FALSE,
 UNIQUE KEY uq_customer_address (CustomerID,AddressID),
 DefaultCustomerID BIGINT GENERATED ALWAYS AS
  (CASE WHEN IsDefault=TRUE THEN CustomerID ELSE NULL END) STORED,
 UNIQUE KEY uq_one_default_address (DefaultCustomerID),
 CHECK (AddressType IN ('Home','Work','Other')),
 FOREIGN KEY (CustomerID) REFERENCES Customer(CustomerID)
) ENGINE=InnoDB;

CREATE TABLE Category (
 CategoryID BIGINT AUTO_INCREMENT PRIMARY KEY,
 CategoryName VARCHAR(100) NOT NULL UNIQUE, Description TEXT
) ENGINE=InnoDB;

CREATE TABLE Product (
 ProductID BIGINT AUTO_INCREMENT PRIMARY KEY, CategoryID BIGINT NOT NULL,
 ProductName VARCHAR(180) NOT NULL, Description TEXT,
 Price DECIMAL(12,2) NOT NULL, StockQuantity INT NOT NULL,
 Brand VARCHAR(100), ProductStatus VARCHAR(15) NOT NULL,
 CHECK (Price>=0), CHECK (StockQuantity>=0),
 CHECK (ProductStatus IN ('Active','OutOfStock','Discontinued')),
 FOREIGN KEY (CategoryID) REFERENCES Category(CategoryID)
) ENGINE=InnoDB;

CREATE TABLE Cart (
 CartID BIGINT AUTO_INCREMENT PRIMARY KEY, CustomerID BIGINT NOT NULL,
 CreatedDate TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
 LastUpdated TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
 CartStatus VARCHAR(10) NOT NULL,
 ActiveCustomerID BIGINT GENERATED ALWAYS AS
  (CASE WHEN CartStatus='Active' THEN CustomerID ELSE NULL END) STORED,
 UNIQUE KEY uq_one_active_cart (ActiveCustomerID),
 CHECK (CartStatus IN ('Active','Converted','Abandoned')),
 FOREIGN KEY (CustomerID) REFERENCES Customer(CustomerID)
) ENGINE=InnoDB;

CREATE TABLE CartItem (
 CartID BIGINT NOT NULL, ProductID BIGINT NOT NULL, Quantity INT NOT NULL,
 AddedAt TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
 PRIMARY KEY (CartID,ProductID), CHECK (Quantity>0),
 FOREIGN KEY (CartID) REFERENCES Cart(CartID) ON DELETE CASCADE,
 FOREIGN KEY (ProductID) REFERENCES Product(ProductID)
) ENGINE=InnoDB;

CREATE TABLE RetailOrder (
 OrderID BIGINT AUTO_INCREMENT PRIMARY KEY, CustomerID BIGINT NOT NULL,
 ShippingAddressID BIGINT NOT NULL,
 OrderDate TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
 OrderStatus VARCHAR(12) NOT NULL,
 CHECK (OrderStatus IN ('Pending','Confirmed','Shipped','Delivered','Cancelled','Returned')),
 FOREIGN KEY (CustomerID) REFERENCES Customer(CustomerID),
 FOREIGN KEY (CustomerID,ShippingAddressID) REFERENCES Address(CustomerID,AddressID)
) ENGINE=InnoDB;

CREATE TABLE OrderItem (
 OrderID BIGINT NOT NULL, ProductID BIGINT NOT NULL, Quantity INT NOT NULL,
 UnitPriceAtPurchase DECIMAL(12,2) NOT NULL,
 DiscountAmount DECIMAL(12,2) NOT NULL DEFAULT 0,
 PRIMARY KEY (OrderID,ProductID),
 CHECK (Quantity>0), CHECK (UnitPriceAtPurchase>=0),
 CHECK (DiscountAmount>=0 AND DiscountAmount<=Quantity*UnitPriceAtPurchase),
 FOREIGN KEY (OrderID) REFERENCES RetailOrder(OrderID) ON DELETE CASCADE,
 FOREIGN KEY (ProductID) REFERENCES Product(ProductID)
) ENGINE=InnoDB;

CREATE TABLE Payment (
 PaymentID BIGINT AUTO_INCREMENT PRIMARY KEY, OrderID BIGINT NOT NULL,
 PaymentDate TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
 Amount DECIMAL(12,2) NOT NULL, PaymentMethod VARCHAR(20) NOT NULL,
 PaymentStatus VARCHAR(12) NOT NULL, AccountID BIGINT NULL,
 CHECK (Amount>0),
 CHECK (PaymentMethod IN ('Card','BankTransfer','UPI','COD','Wallet','Other')),
 CHECK (PaymentStatus IN ('Initiated','Successful','Failed','Refunded','Cancelled')),
 FOREIGN KEY (OrderID) REFERENCES RetailOrder(OrderID),
 FOREIGN KEY (AccountID) REFERENCES BankAccount(AccountID)
) ENGINE=InnoDB;

CREATE TABLE Shipment (
 ShipmentID BIGINT AUTO_INCREMENT PRIMARY KEY, OrderID BIGINT NOT NULL UNIQUE,
 TrackingNumber VARCHAR(80) UNIQUE, ShipmentDate TIMESTAMP NULL,
 ExpectedDeliveryDate DATE NULL, ActualDeliveryDate DATE NULL,
 ShipmentStatus VARCHAR(10) NOT NULL,
 CHECK (ShipmentStatus IN ('Packed','Shipped','InTransit','Delivered','Returned')),
 CHECK (ExpectedDeliveryDate IS NULL OR ShipmentDate IS NULL OR
        ExpectedDeliveryDate>=DATE(ShipmentDate)),
 FOREIGN KEY (OrderID) REFERENCES RetailOrder(OrderID)
) ENGINE=InnoDB;

CREATE TABLE Review (
 ReviewID BIGINT AUTO_INCREMENT PRIMARY KEY, CustomerID BIGINT NOT NULL,
 ProductID BIGINT NOT NULL, Rating SMALLINT NOT NULL, Comment TEXT,
 ReviewDate TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
 UNIQUE KEY uq_customer_product_review (CustomerID,ProductID),
 CHECK (Rating BETWEEN 1 AND 5),
 FOREIGN KEY (CustomerID) REFERENCES Customer(CustomerID),
 FOREIGN KEY (ProductID) REFERENCES Product(ProductID)
) ENGINE=InnoDB;


INSERT INTO Customer(UserID,PasswordHash,FirstName,LastName,Email,CustomerStatus) VALUES
('riya01','hash_demo_01','Riya','Sharma','riya@example.com','Active'),
('arjun02','hash_demo_02','Arjun','Mehta','arjun@example.com','Active');

INSERT INTO CustomerPhone VALUES
(1,'9876500001'),(1,'9876500002'),(2,'9876500003');

INSERT INTO BankAccount(CustomerID,AccountNumber,BankName,AccountType,AccountStatus) VALUES
(1,'ACCT10001','HDFC Bank','Savings','Active'),
(2,'ACCT10002','SBI','Savings','Active');

INSERT INTO Address(CustomerID,AddressLine1,City,State,PINCode,AddressType,IsDefault) VALUES
(1,'12 Green Park','Patiala','Punjab','147001','Home',TRUE),
(2,'45 Model Town','Chandigarh','Chandigarh','160017','Home',TRUE);

INSERT INTO Category(CategoryName,Description) VALUES
('Electronics','Electronic devices and accessories'),
('Books','Printed and educational books');

INSERT INTO Product(CategoryID,ProductName,Description,Price,StockQuantity,Brand,ProductStatus) VALUES
(1,'Wireless Mouse','Wireless optical mouse',799.00,40,'LogiTech','Active'),
(2,'DBMS Fundamentals','Database systems textbook',599.00,25,'Academic Press','Active');

INSERT INTO Cart(CustomerID,CartStatus) VALUES (1,'Active');
INSERT INTO CartItem(CartID,ProductID,Quantity) VALUES (1,1,2);

INSERT INTO RetailOrder(CustomerID,ShippingAddressID,OrderStatus) VALUES
(1,1,'Confirmed'),(2,2,'Pending');

INSERT INTO OrderItem(OrderID,ProductID,Quantity,UnitPriceAtPurchase,DiscountAmount) VALUES
(1,1,2,799.00,50.00),(1,2,1,599.00,0.00),(2,2,1,599.00,20.00);

INSERT INTO Payment(OrderID,Amount,PaymentMethod,PaymentStatus,AccountID) VALUES
(1,2147.00,'UPI','Successful',NULL),(2,579.00,'BankTransfer','Initiated',2);

INSERT INTO Shipment(OrderID,TrackingNumber,ShipmentDate,ExpectedDeliveryDate,ShipmentStatus) VALUES
(1,'TRK-ONLINE-001',CURRENT_TIMESTAMP,DATE_ADD(CURRENT_DATE,INTERVAL 4 DAY),'Shipped');

INSERT INTO Review(CustomerID,ProductID,Rating,Comment) VALUES
(1,1,5,'Good quality and works well.');


SHOW TABLES;

SELECT o.OrderID,c.FirstName,c.LastName,o.OrderDate,a.City,a.PINCode,o.OrderStatus
FROM RetailOrder o JOIN Customer c ON c.CustomerID=o.CustomerID
JOIN Address a ON a.AddressID=o.ShippingAddressID AND a.CustomerID=o.CustomerID
ORDER BY o.OrderID;

SELECT oi.OrderID,p.ProductName,oi.Quantity,oi.UnitPriceAtPurchase,oi.DiscountAmount,
       oi.Quantity*oi.UnitPriceAtPurchase-oi.DiscountAmount AS ItemTotal
FROM OrderItem oi JOIN Product p ON p.ProductID=oi.ProductID
ORDER BY oi.OrderID,p.ProductName;

SELECT OrderID,SUM(Quantity*UnitPriceAtPurchase-DiscountAmount) AS TotalAmount
FROM OrderItem GROUP BY OrderID ORDER BY OrderID;

SELECT o.OrderID,p.PaymentID,p.Amount,p.PaymentMethod,p.PaymentStatus,
       s.TrackingNumber,s.ShipmentStatus
FROM RetailOrder o LEFT JOIN Payment p ON p.OrderID=o.OrderID
LEFT JOIN Shipment s ON s.OrderID=o.OrderID ORDER BY o.OrderID,p.PaymentID;

SELECT p.ProductID,p.ProductName,c.CategoryName,p.Price,p.StockQuantity,
       p.Price*p.StockQuantity AS StockValue
FROM Product p JOIN Category c ON c.CategoryID=p.CategoryID;

SELECT c.FirstName,c.LastName,p.ProductName,r.Rating,r.Comment,r.ReviewDate
FROM Review r JOIN Customer c ON c.CustomerID=r.CustomerID
JOIN Product p ON p.ProductID=r.ProductID;


DELIMITER //

CREATE TRIGGER trg_validate_order_item
BEFORE INSERT ON OrderItem FOR EACH ROW
BEGIN
 DECLARE v_stock INT DEFAULT NULL;
 DECLARE v_product_status VARCHAR(15) DEFAULT NULL;
 IF NEW.Quantity IS NULL OR NEW.Quantity<=0 THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Order quantity must be greater than zero';
 END IF;
 IF NEW.UnitPriceAtPurchase IS NULL OR NEW.UnitPriceAtPurchase<0 THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Purchase price cannot be negative';
 END IF;
 SELECT StockQuantity,ProductStatus INTO v_stock,v_product_status
 FROM Product WHERE ProductID=NEW.ProductID FOR UPDATE;
 IF v_stock IS NULL THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Product does not exist';
 END IF;
 IF v_product_status<>'Active' THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Product is not active';
 END IF;
 IF v_stock<NEW.Quantity THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Insufficient product stock';
 END IF;
 IF NEW.DiscountAmount<0 OR NEW.DiscountAmount>NEW.Quantity*NEW.UnitPriceAtPurchase THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Invalid discount amount';
 END IF;
END //

CREATE TRIGGER trg_reduce_stock_after_order_item
AFTER INSERT ON OrderItem FOR EACH ROW
BEGIN
 UPDATE Product
 SET ProductStatus=CASE WHEN StockQuantity-NEW.Quantity=0
                        THEN 'OutOfStock' ELSE ProductStatus END,
     StockQuantity=StockQuantity-NEW.Quantity
 WHERE ProductID=NEW.ProductID;
END //

CREATE FUNCTION fn_order_total(p_order_id BIGINT)
RETURNS DECIMAL(12,2) READS SQL DATA
BEGIN
 DECLARE v_total DECIMAL(12,2) DEFAULT 0.00;
 IF p_order_id IS NULL OR p_order_id<=0 THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='A valid OrderID is required';
 END IF;
 SELECT COALESCE(SUM(Quantity*UnitPriceAtPurchase-DiscountAmount),0)
 INTO v_total FROM OrderItem WHERE OrderID=p_order_id;
 RETURN v_total;
END //

CREATE FUNCTION fn_customer_order_count(p_customer_id BIGINT)
RETURNS INT READS SQL DATA
BEGIN
 DECLARE v_count INT DEFAULT 0;
 IF p_customer_id IS NULL OR p_customer_id<=0 THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='A valid CustomerID is required';
 END IF;
 SELECT COUNT(*) INTO v_count FROM RetailOrder WHERE CustomerID=p_customer_id;
 RETURN v_count;
END //

CREATE PROCEDURE sp_place_order(
 IN p_customer_id BIGINT,IN p_address_id BIGINT,
 IN p_product_id BIGINT,IN p_quantity INT,OUT p_new_order_id BIGINT)
BEGIN
 DECLARE v_price DECIMAL(12,2) DEFAULT NULL;
 DECLARE v_address_owner BIGINT DEFAULT NULL;
 DECLARE EXIT HANDLER FOR SQLEXCEPTION
 BEGIN ROLLBACK; RESIGNAL; END;
 SET p_new_order_id=NULL;
 IF p_quantity IS NULL OR p_quantity<=0 THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Order quantity must be greater than zero';
 END IF;
 START TRANSACTION;
 SELECT CustomerID INTO v_address_owner FROM Address WHERE AddressID=p_address_id;
 IF v_address_owner IS NULL OR v_address_owner<>p_customer_id THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Shipping address does not belong to customer';
 END IF;
 SELECT Price INTO v_price FROM Product
 WHERE ProductID=p_product_id AND ProductStatus='Active' FOR UPDATE;
 IF v_price IS NULL THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Product does not exist or is not active';
 END IF;
 INSERT INTO RetailOrder(CustomerID,ShippingAddressID,OrderStatus)
 VALUES(p_customer_id,p_address_id,'Pending');
 SET p_new_order_id=LAST_INSERT_ID();
 INSERT INTO OrderItem(OrderID,ProductID,Quantity,UnitPriceAtPurchase,DiscountAmount)
 VALUES(p_new_order_id,p_product_id,p_quantity,v_price,0);
 COMMIT;
END //

CREATE PROCEDURE sp_update_order_status(
 IN p_order_id BIGINT,IN p_new_status VARCHAR(12),OUT p_message VARCHAR(120))
BEGIN
 DECLARE v_exists INT DEFAULT 0;
 DECLARE EXIT HANDLER FOR SQLEXCEPTION
 BEGIN ROLLBACK; RESIGNAL; END;
 SET p_message=NULL;
 IF p_new_status IS NULL OR p_new_status NOT IN
 ('Pending','Confirmed','Shipped','Delivered','Cancelled','Returned') THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Invalid order status';
 END IF;
 START TRANSACTION;
 SELECT COUNT(*) INTO v_exists FROM RetailOrder WHERE OrderID=p_order_id FOR UPDATE;
 IF v_exists=0 THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Order ID does not exist';
 END IF;
 UPDATE RetailOrder SET OrderStatus=p_new_status WHERE OrderID=p_order_id;
 SET p_message='Order status updated successfully';
 COMMIT;
END //

CREATE PROCEDURE sp_customer_order_summary()
BEGIN
 DECLARE v_done INT DEFAULT 0;
 DECLARE v_customer_id BIGINT;
 DECLARE v_first_name VARCHAR(80);
 DECLARE v_last_name VARCHAR(80);
 DECLARE v_order_count INT DEFAULT 0;
 DECLARE v_total_amount DECIMAL(12,2) DEFAULT 0;
 DECLARE cur_customers CURSOR FOR
  SELECT CustomerID,FirstName,LastName FROM Customer ORDER BY CustomerID;
 DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done=1;
 DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN RESIGNAL; END;
 DROP TEMPORARY TABLE IF EXISTS tmp_customer_summary;
 CREATE TEMPORARY TABLE tmp_customer_summary(
  CustomerID BIGINT,CustomerName VARCHAR(170),OrderCount INT,
  TotalOrderValue DECIMAL(12,2));
 OPEN cur_customers;
 customer_loop: LOOP
  FETCH cur_customers INTO v_customer_id,v_first_name,v_last_name;
  IF v_done=1 THEN LEAVE customer_loop; END IF;
  SELECT COUNT(*),COALESCE(SUM(x.OrderTotal),0)
  INTO v_order_count,v_total_amount
  FROM (
   SELECT o.OrderID,COALESCE(SUM(oi.Quantity*oi.UnitPriceAtPurchase-oi.DiscountAmount),0) OrderTotal
   FROM RetailOrder o LEFT JOIN OrderItem oi ON oi.OrderID=o.OrderID
   WHERE o.CustomerID=v_customer_id GROUP BY o.OrderID
  ) x;
  INSERT INTO tmp_customer_summary VALUES
  (v_customer_id,CONCAT(v_first_name,' ',v_last_name),v_order_count,v_total_amount);
 END LOOP;
 CLOSE cur_customers;
 SELECT * FROM tmp_customer_summary ORDER BY CustomerID;
END //

CREATE PROCEDURE sp_product_inventory_review(IN p_low_stock_limit INT)
BEGIN
 DECLARE v_done INT DEFAULT 0;
 DECLARE v_product_id BIGINT;
 DECLARE v_product_name VARCHAR(180);
 DECLARE v_stock INT;
 DECLARE v_status VARCHAR(20);
 DECLARE cur_products CURSOR FOR
  SELECT ProductID,ProductName,StockQuantity FROM Product ORDER BY ProductID;
 DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done=1;
 DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN RESIGNAL; END;
 IF p_low_stock_limit IS NULL OR p_low_stock_limit<0 THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Low-stock limit cannot be negative';
 END IF;
 DROP TEMPORARY TABLE IF EXISTS tmp_inventory_review;
 CREATE TEMPORARY TABLE tmp_inventory_review(
  ProductID BIGINT,ProductName VARCHAR(180),StockQuantity INT,StockCategory VARCHAR(20));
 OPEN cur_products;
 product_loop: LOOP
  FETCH cur_products INTO v_product_id,v_product_name,v_stock;
  IF v_done=1 THEN LEAVE product_loop; END IF;
  IF v_stock=0 THEN SET v_status='OUT OF STOCK';
  ELSEIF v_stock<=p_low_stock_limit THEN SET v_status='LOW STOCK';
  ELSE SET v_status='SUFFICIENT STOCK';
  END IF;
  INSERT INTO tmp_inventory_review VALUES(v_product_id,v_product_name,v_stock,v_status);
 END LOOP;
 CLOSE cur_products;
 SELECT * FROM tmp_inventory_review ORDER BY ProductID;
END //

DELIMITER ;


SELECT fn_order_total(1) AS OrderTotal;
SELECT CustomerID,FirstName,LastName,
       fn_customer_order_count(CustomerID) AS TotalOrders
FROM Customer ORDER BY CustomerID;

CALL sp_customer_order_summary();
CALL sp_product_inventory_review(10);

SET @status_message='';
CALL sp_update_order_status(2,'Confirmed',@status_message);
SELECT @status_message AS Result;



SHOW TABLES;
SHOW TRIGGERS;
SHOW PROCEDURE STATUS WHERE Db='OnlineRetailDB';
SHOW FUNCTION STATUS WHERE Db='OnlineRetailDB';


