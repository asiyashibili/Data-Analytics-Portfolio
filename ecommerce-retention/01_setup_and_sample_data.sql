-- E-commerce retention and revenue | PostgreSQL
-- Run this file first. It creates an isolated schema and loads fictional sample data.
CREATE SCHEMA IF NOT EXISTS ecommerce_retention;
CREATE TABLE IF NOT EXISTS ecommerce_retention.customers (
 customer_id integer PRIMARY KEY, customer_name text NOT NULL, signup_date date NOT NULL, region text NOT NULL
);
CREATE TABLE IF NOT EXISTS ecommerce_retention.orders (
 order_id integer PRIMARY KEY, customer_id integer NOT NULL REFERENCES ecommerce_retention.customers(customer_id),
 order_date date NOT NULL, status text NOT NULL CHECK (status IN ('completed','cancelled','refunded'))
);
CREATE TABLE IF NOT EXISTS ecommerce_retention.order_items (
 order_item_id integer PRIMARY KEY, order_id integer NOT NULL REFERENCES ecommerce_retention.orders(order_id),
 product_name text NOT NULL, category text NOT NULL, quantity integer NOT NULL CHECK (quantity > 0),
 unit_price numeric(10,2) NOT NULL CHECK (unit_price >= 0)
);
INSERT INTO ecommerce_retention.customers VALUES
(1,'Asha Patel','2025-08-10','West'),(2,'Mina Shah','2025-08-14','West'),(3,'Leah Kim','2025-08-20','East'),(4,'Nora Singh','2025-08-25','South'),
(5,'Zoe Chen','2025-09-02','East'),(6,'Ira Das','2025-09-11','South'),(7,'Eva Rao','2025-09-18','West'),(8,'Maya Ali','2025-09-22','North'),
(9,'Noor Iyer','2025-10-01','South'),(10,'Tara Bose','2025-10-10','East'),(11,'Riya Nair','2025-10-16','North'),(12,'Anya Roy','2025-10-28','West')
ON CONFLICT (customer_id) DO NOTHING;
INSERT INTO ecommerce_retention.orders VALUES
(1001,1,'2025-09-03','completed'),(1002,2,'2025-09-08','completed'),(1003,3,'2025-09-12','completed'),(1004,4,'2025-09-19','completed'),(1005,5,'2025-09-23','completed'),(1006,6,'2025-09-29','completed'),
(1007,1,'2025-10-04','completed'),(1008,7,'2025-10-05','completed'),(1009,8,'2025-10-09','completed'),(1010,2,'2025-10-14','completed'),(1011,9,'2025-10-18','completed'),(1012,3,'2025-10-23','completed'),(1013,10,'2025-10-27','completed'),(1014,4,'2025-10-30','completed'),
(1015,5,'2025-11-02','completed'),(1016,6,'2025-11-07','completed'),(1017,1,'2025-11-12','completed'),(1018,7,'2025-11-15','completed'),(1019,11,'2025-11-18','completed'),(1020,2,'2025-11-23','completed'),(1021,9,'2025-11-28','completed'),(1022,12,'2025-11-30','completed'),
(1023,3,'2025-12-03','completed'),(1024,5,'2025-12-06','completed'),(1025,6,'2025-12-09','completed'),(1026,1,'2025-12-14','completed'),(1027,8,'2025-12-17','completed'),(1028,10,'2025-12-20','completed'),(1029,11,'2025-12-22','completed'),(1030,4,'2025-12-26','completed'),(1031,12,'2025-12-28','completed'),(1032,7,'2025-12-30','cancelled')
ON CONFLICT (order_id) DO NOTHING;
INSERT INTO ecommerce_retention.order_items VALUES
(1,1001,'Everyday Tote','Accessories',1,32),(2,1001,'Steel Bottle','Home',2,18),(3,1002,'Wireless Mouse','Electronics',1,28),(4,1002,'Notebook Set','Stationery',2,12),(5,1003,'Desk Lamp','Home',1,46),(6,1004,'Running Socks','Apparel',3,9),(7,1005,'Wireless Mouse','Electronics',1,28),(8,1005,'Everyday Tote','Accessories',1,32),(9,1006,'Notebook Set','Stationery',3,12),
(10,1007,'Desk Lamp','Home',1,46),(11,1007,'Steel Bottle','Home',1,18),(12,1008,'Running Socks','Apparel',2,9),(13,1009,'Everyday Tote','Accessories',1,32),(14,1010,'Wireless Mouse','Electronics',2,28),(15,1011,'Desk Lamp','Home',1,46),(16,1012,'Notebook Set','Stationery',2,12),(17,1013,'Steel Bottle','Home',2,18),(18,1014,'Everyday Tote','Accessories',1,32),
(19,1015,'Running Socks','Apparel',2,9),(20,1016,'Notebook Set','Stationery',2,12),(21,1017,'Wireless Mouse','Electronics',1,28),(22,1017,'Steel Bottle','Home',1,18),(23,1018,'Everyday Tote','Accessories',1,32),(24,1019,'Desk Lamp','Home',1,46),(25,1020,'Notebook Set','Stationery',3,12),(26,1021,'Wireless Mouse','Electronics',1,28),(27,1022,'Running Socks','Apparel',2,9),
(28,1023,'Desk Lamp','Home',1,46),(29,1024,'Everyday Tote','Accessories',1,32),(30,1025,'Steel Bottle','Home',2,18),(31,1026,'Wireless Mouse','Electronics',1,28),(32,1027,'Notebook Set','Stationery',2,12),(33,1028,'Desk Lamp','Home',1,46),(34,1029,'Running Socks','Apparel',3,9),(35,1030,'Everyday Tote','Accessories',1,32),(36,1031,'Steel Bottle','Home',1,18),(37,1032,'Wireless Mouse','Electronics',1,28)
ON CONFLICT (order_item_id) DO NOTHING;
