CREATE DATABASE RetailDB;
USE RetailDB;
-- Customers Table
CREATE TABLE Customers (
    Customer_ID INT PRIMARY KEY,
    Name VARCHAR(50),
    Age INT,
    Gender VARCHAR(10),
    City VARCHAR(50),
    Loyalty_Status VARCHAR(20),
    Signup_Date DATE
);

-- Products Table
CREATE TABLE Products (
    Product_ID INT PRIMARY KEY,
    Category VARCHAR(50),
    Subcategory VARCHAR(50),
    Brand VARCHAR(50),
    Price DECIMAL(10,2),
    Stock_Level INT
);

-- Stores Table
CREATE TABLE Stores (
    Store_ID INT PRIMARY KEY,
    Location VARCHAR(50),
    Manager VARCHAR(50),
    Store_Type VARCHAR(20)
);

-- Suppliers Table
CREATE TABLE Suppliers (
    Supplier_ID INT PRIMARY KEY,
    Supplier_Name VARCHAR(50),
    Contact VARCHAR(50),
    Region VARCHAR(50)
);

-- Sales Table
CREATE TABLE Sales (
    Sale_ID INT PRIMARY KEY,
    Customer_ID INT,
    Product_ID INT,
    Store_ID INT,
    Date DATE,
    Quantity INT,
    Discount DECIMAL(5,2),
    Total_Amount DECIMAL(10,2),
    Payment_Method VARCHAR(20),
    FOREIGN KEY (Customer_ID) REFERENCES Customers(Customer_ID),
    FOREIGN KEY (Product_ID) REFERENCES Products(Product_ID),
    FOREIGN KEY (Store_ID) REFERENCES Stores(Store_ID)
);

-- Inventory Table
CREATE TABLE Inventory (
    Product_ID INT,
    Store_ID INT,
    Stock_On_Hand INT,
    Reorder_Level INT,
    FOREIGN KEY (Product_ID) REFERENCES Products(Product_ID),
    FOREIGN KEY (Store_ID) REFERENCES Stores(Store_ID)
);

-- Customers
INSERT INTO Customers VALUES
(1, 'Amit Sharma', 28, 'Male', 'Bengaluru', 'Gold', '2022-01-15'),
(2, 'Priya Rao', 34, 'Female', 'Mumbai', 'Silver', '2021-11-20'),
(3, 'Rahul Verma', 40, 'Male', 'Delhi', 'Gold', '2020-05-10');

-- Products
INSERT INTO Products VALUES
(101, 'Electronics', 'Mobile', 'Samsung', 15000, 200),
(102, 'Electronics', 'Laptop', 'Dell', 55000, 50),
(103, 'Clothing', 'Shirt', 'Nike', 2000, 500);

-- Stores
INSERT INTO Stores VALUES
(201, 'Bengaluru', 'Meena', 'Mall'),
(202, 'Mumbai', 'Arjun', 'Standalone');

-- Suppliers
INSERT INTO Suppliers VALUES
(301, 'Samsung India', 'contact@samsung.com', 'South'),
(302, 'Dell India', 'contact@dell.com', 'West'),
(303, 'Nike India', 'contact@nike.com', 'North');

-- Sales
INSERT INTO Sales VALUES
(401, 1, 101, 201, '2023-11-10', 2, 10, 27000, 'Credit Card'),
(402, 2, 102, 202, '2023-11-12', 1, 5, 52250, 'UPI'),
(403, 3, 103, 201, '2023-11-15', 3, 0, 6000, 'Cash');

-- Inventory
INSERT INTO Inventory VALUES
(101, 201, 20, 10),
(102, 202, 5, 5),
(103, 201, 50, 20);

-- Q1. Which brand contributes the highest revenue in each category?
WITH BrandRevenue AS (
  SELECT p.Category,
         p.Brand,
         SUM(s.Total_Amount) AS Revenue
  FROM Sales s
  JOIN Products p ON s.Product_ID = p.Product_ID
  GROUP BY p.Category, p.Brand
)
SELECT Category,
       Brand,
       Revenue,
       RANK() OVER (PARTITION BY Category ORDER BY Revenue DESC) AS brand_rank
FROM BrandRevenue;

-- Q2: What is the impact of discounts on sales volume?
SELECT CASE WHEN Discount > 0 THEN 'Discounted' ELSE 'Non-Discounted' END AS Sale_Type,
       AVG(Quantity) AS Avg_Quantity
FROM Sales
GROUP BY Sale_Type;

-- Q3: Which payment method is most popular among loyalty customers?
SELECT Payment_Method, COUNT(*) AS Usage_Count
FROM Sales s
JOIN Customers c ON s.Customer_ID = c.Customer_ID
WHERE c.Loyalty_Status = 'Gold'
GROUP BY Payment_Method
ORDER BY Usage_Count DESC;

-- Q4: Which suppliers provide products that often hit reorder levels?
SELECT sup.Supplier_Name, COUNT(*) AS Stockout_Count
FROM Inventory i
JOIN Products p ON i.Product_ID = p.Product_ID
JOIN Suppliers sup 
     ON p.Brand LIKE CONCAT('%', SUBSTRING_INDEX(sup.Supplier_Name, ' ', 1), '%')
WHERE i.Stock_On_Hand <= i.Reorder_Level
GROUP BY sup.Supplier_Name
ORDER BY Stockout_Count DESC;

-- Q5: Which store type generates the highest average revenue per transaction?
SELECT st.Store_Type, AVG(s.Total_Amount) AS Avg_Revenue
FROM Sales s
JOIN Stores st ON s.Store_ID = st.Store_ID
GROUP BY st.Store_Type
ORDER BY Avg_Revenue DESC;