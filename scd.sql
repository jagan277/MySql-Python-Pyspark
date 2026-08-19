/* 1. Create three dimension tables — DimProduct_Type1, DimProduct_Type2, DimProduct_Type3 — with 
appropriate columns and constraints (no surrogate key; ProductID is the primary/business key). 
For Type 2, decide what composite key makes sense given ProductID will repeat. 
*/

CREATE TABLE DimProduct_Type1 (
    ProductID INT PRIMARY KEY,
    ProductName VARCHAR(100),
    Category VARCHAR(50),
    Price DECIMAL(10, 2),
    Supplier VARCHAR(50)
);

CREATE TABLE DimProduct_Type2 (
    ProductID INT,
    ProductName VARCHAR(100),
    Category VARCHAR(50),
    Price DECIMAL(10, 2),
    Supplier VARCHAR(50),
    StartDate DATE NOT NULL,
    EndDate DATE DEFAULT NULL,
    IsCurrent TINYINT(1) DEFAULT 1,
    PRIMARY KEY (ProductID, StartDate)
);

CREATE TABLE DimProduct_Type3 (
    ProductID INT PRIMARY KEY,
    ProductName VARCHAR(100),
    Category VARCHAR(50),
    PrevCategory VARCHAR(50) DEFAULT NULL,
    Price DECIMAL(10, 2),
    PrevPrice DECIMAL(10, 2) DEFAULT NULL,
    Supplier VARCHAR(50),
    PrevSupplier VARCHAR(50) DEFAULT NULL
);

-- 2. Load all 10 products into each of the three tables as the initial baseline. 

INSERT INTO DimProduct_Type1 values
(101,'Wireless Mouse','Electronics',799,'TechSource'),
(102, 'Office Chair', 'Furniture', 4500, 'ComfortWorks'),
(103, 'Notebook Set', 'Stationery', 150, 'PaperPlus'),
(104, 'LED Monitor', 'Electronics', 9500, 'TechSource'),
(105, 'Standing Desk', 'Furniture', 12000, 'ComfortWorks'),
(106, 'Backpack', 'Accessories', 1200, 'UrbanGear'),
(107, 'Water Bottle', 'Accessories', 350, 'UrbanGear'),
(108, 'Desk Lamp', 'Furniture', 899, 'ComfortWorks'),
(109, 'Bluetooth Speaker', 'Electronics', 2500, 'TechSource'),
(110, 'Notebook Cover', 'Stationery', 99, 'PaperPlus');

/* 3. Apply the 4 incoming changes to DimProduct_Type1 using direct UPDATE statements. Query the table 
afterward and confirm no history remains. 
*/

SELECT * from DimProduct_Type1;
UPDATE DimProduct_Type1 SET Price = 699 WHERE ProductID = 101;
UPDATE DimProduct_Type1 SET Supplier='VisionTech' where ProductID=104;
UPDATE DimProduct_Type1 SET Category = 'Travel' WHERE ProductID = 106;
UPDATE DimProduct_Type1 SET Price = 749 WHERE ProductID = 108;

set sql_safe_updates=0;

/* 4. Apply the same 4 changes to DimProduct_Type2 using the expire-then-insert pattern. Write a query 
that returns only the current version of each product, and a second query that returns the full history for 
ProductID 101 specifically.
*/

SELECT * from DimProduct_Type2;

INSERT INTO DimProduct_Type2 (ProductID, ProductName, Category, Price, Supplier, StartDate, EndDate, IsCurrent) VALUES
(101, 'Wireless Mouse', 'Electronics', 799.00, 'TechSource', '2026-07-20', NULL, 1),
(102, 'Office Chair', 'Furniture', 4500.00, 'ComfortWorks', '2026-07-20', NULL, 1),
(103, 'Notebook Set', 'Stationery', 150.00, 'PaperPlus', '2026-07-20', NULL, 1),
(104, 'LED Monitor', 'Electronics', 9500.00, 'TechSource', '2026-07-20', NULL, 1),
(105, 'Standing Desk', 'Furniture', 12000.00, 'ComfortWorks', '2026-07-20', NULL, 1),
(106, 'Backpack', 'Accessories', 1200.00, 'UrbanGear', '2026-07-20', NULL, 1),
(107, 'Water Bottle', 'Accessories', 350.00, 'UrbanGear', '2026-07-20', NULL, 1),
(108, 'Desk Lamp', 'Furniture', 899.00, 'ComfortWorks', '2026-07-20', NULL, 1),
(109, 'Bluetooth Speaker', 'Electronics', 2500.00, 'TechSource', '2026-07-20', NULL, 1),
(110, 'Notebook Cover', 'Stationery', 99.00, 'PaperPlus', '2026-07-20', NULL, 1);

UPDATE DimProduct_Type2
SET EndDate = CURDATE(),
    IsCurrent = 0
WHERE ProductID IN (101, 104, 106, 108) 
  AND IsCurrent = 1;
  
  INSERT INTO DimProduct_Type2 VALUES 
(101, 'Wireless Mouse', 'Electronics', 699, 'TechSource', CURDATE(), NULL, 1),
(104, 'LED Monitor', 'Electronics', 9500, 'VisionTech', CURDATE(), NULL, 1),
(106, 'Backpack', 'Travel', 1200, 'UrbanGear', CURDATE(), NULL, 1),
(108, 'Desk Lamp', 'Furniture', 749, 'ComfortWorks', CURDATE(), NULL, 1);

SELECT * FROM DimProduct_Type2 WHERE IsCurrent = 1;

SELECT * FROM DimProduct_Type2 WHERE ProductID = 101 ORDER BY StartDate;
/* 5. Apply the same 4 changes to DimProduct_Type3, shifting the changed column's old value into its 
corresponding "Previous" column. Identify which single piece of information would be permanently lost 
if ProductID 101's price changed a second time.
*/

UPDATE DimProduct_Type3 
SET PrevPrice = Price, Price = 699.00 
WHERE ProductID = 101;

UPDATE DimProduct_Type3 
SET PrevSupplier = Supplier, Supplier = 'VisionTech' 
WHERE ProductID = 104;

UPDATE DimProduct_Type3 
SET PrevCategory = Category, Category = 'Travel' 
WHERE ProductID = 106;

UPDATE DimProduct_Type3 
SET PrevPrice = Price, Price = 749.00 
WHERE ProductID = 108;

-- 6. Write one query that would only work correctly against the Type 2 table and explain why the Type 1 
-- and Type 3 tables can't answer it (e.g., "What was the price of ProductID 101 before the most recent 
-- change?")

WITH InitialPrices AS (
    SELECT 
        ProductID,
        Price AS InitialPrice,
        ROW_NUMBER() OVER (PARTITION BY ProductID ORDER BY StartDate ASC) AS RowNum
    FROM DimProduct_Type2
)
SELECT 
    t2.ProductID,
    t2.ProductName,
    init.InitialPrice,
    t2.Price AS CurrentPrice,
    (t2.Price - init.InitialPrice) AS PriceDifference
FROM DimProduct_Type2 t2
JOIN InitialPrices init 
  ON t2.ProductID = init.ProductID 
 AND init.RowNum = 1
WHERE t2.IsCurrent = 1 
  AND t2.Price <> init.InitialPrice;


