-- Creating database
CREATE DATABASE IF NOT EXISTS retail_dw;
USE retail_dw;

-- DROP TABLE IF EXISTS fact_sales;       
-- DROP TABLE IF EXISTS dim_customer;
-- DROP TABLE IF EXISTS dim_product;
-- DROP TABLE IF EXISTS dim_store;
-- DROP TABLE IF EXISTS dim_supplier;
-- DROP TABLE IF EXISTS dim_date;

-- Dimension Tables

-- Customer Dimension
CREATE TABLE dim_customer (
    Customer_Key INT AUTO_INCREMENT PRIMARY KEY,
    Customer_ID VARCHAR(50) NOT NULL,  -- natural key
    Gender CHAR(1),
    Age VARCHAR(10),
    Occupation INT,
    City_Category CHAR(1),
    Stay_In_Current_City_Years INT,
    Marital_Status TINYINT
);

-- Product Dimension
CREATE TABLE dim_product (
    Product_Key INT AUTO_INCREMENT PRIMARY KEY,
    Product_ID VARCHAR(50) NOT NULL,  -- natural key
    Product_Category VARCHAR(50),
    Price DECIMAL(10,2)
);

-- Store Dimension
CREATE TABLE dim_store (
    Store_Key INT AUTO_INCREMENT PRIMARY KEY,
    storeID VARCHAR(50) NOT NULL,
    storeName VARCHAR(100)
);

-- Supplier Dimension
CREATE TABLE dim_supplier (
    Supplier_Key INT AUTO_INCREMENT PRIMARY KEY,
    supplierID VARCHAR(50) NOT NULL,
    supplierName VARCHAR(100)
);

-- Date Dimension
CREATE TABLE dim_date (
    Date_Key INT PRIMARY KEY,  -- YYYYMMDD
    full_date DATE,
    day TINYINT,
    month TINYINT,
    month_name VARCHAR(15),
    quarter TINYINT,
    year INT,
    day_of_week VARCHAR(10),
    week_of_year TINYINT
);

-- Fact Table

CREATE TABLE fact_sales (
    Sales_Key INT AUTO_INCREMENT PRIMARY KEY,
    Date_Key INT,
    Customer_Key INT,
    Product_Key INT,
    Store_Key INT,
    Supplier_Key INT,
    Order_ID VARCHAR(50),  
    Quantity INT,
    Total_Amount DECIMAL(10,2),
    FOREIGN KEY (Date_Key) REFERENCES dim_date(Date_Key),
    FOREIGN KEY (Customer_Key) REFERENCES dim_customer(Customer_Key),
    FOREIGN KEY (Product_Key) REFERENCES dim_product(Product_Key),
    FOREIGN KEY (Store_Key) REFERENCES dim_store(Store_Key),
    FOREIGN KEY (Supplier_Key) REFERENCES dim_supplier(Supplier_Key)
);

-- Creating Indexes for faster joins
CREATE INDEX idx_fact_date ON fact_sales(Date_Key);
CREATE INDEX idx_fact_customer ON fact_sales(Customer_Key);
CREATE INDEX idx_fact_product ON fact_sales(Product_Key);
CREATE INDEX idx_fact_store ON fact_sales(Store_Key);
CREATE INDEX idx_fact_supplier ON fact_sales(Supplier_Key);


