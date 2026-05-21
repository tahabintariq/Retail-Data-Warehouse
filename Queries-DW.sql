-- Q1: Top Revenue-Generating Products on Weekdays and Weekends with Monthly Drill-Down
-- This query identifies the top 5 products by total revenue for each month,
-- split by weekdays and weekends, for a specified year. It ranks products
-- within each month and day type to highlight the highest-grossing items.

WITH ranked_products AS (
    SELECT 
        d.year,
        d.month,
        CASE 
            WHEN d.day_of_week IN ('Saturday','Sunday') THEN 'Weekend'
            ELSE 'Weekday'
        END AS day_type,
        p.Product_ID,
        p.Product_Category,
        SUM(f.Total_Amount) AS total_revenue,
        RANK() OVER (
            PARTITION BY d.year, d.month, 
            CASE 
                WHEN d.day_of_week IN ('Saturday','Sunday') THEN 'Weekend'
                ELSE 'Weekday'
            END
            ORDER BY SUM(f.Total_Amount) DESC
        ) AS revenue_rank
    FROM fact_sales f
    JOIN dim_product p ON f.Product_Key = p.Product_Key
    JOIN dim_date d ON f.Date_Key = d.Date_Key
    WHERE d.year = 2018
    GROUP BY d.year, d.month, day_type, p.Product_ID, p.Product_Category
)
SELECT *
FROM ranked_products
WHERE revenue_rank <= 5
ORDER BY year, month, day_type, revenue_rank;



-- Q2: Customer Demographics by Purchase Amount with City Category Breakdown
-- This query analyzes total purchase amounts by customer gender and age,
-- further detailed by city category. It also shows the number of unique
-- customers and total orders per demographic group.

SELECT 
    c.Gender,
    c.Age,
    c.City_Category,
    SUM(f.Total_Amount) AS total_purchase_amount,
    COUNT(DISTINCT f.Customer_Key) AS total_customers,
    COUNT(f.Sales_Key) AS total_orders
FROM fact_sales f
JOIN dim_customer c ON f.Customer_Key = c.Customer_Key
GROUP BY 
    c.Gender,
    c.Age,
    c.City_Category
ORDER BY 
    c.City_Category,
    c.Gender,
    c.Age;


-- Q3: Product Category Sales by Occupation
-- This query calculates total sales for each product category, broken down
-- by customer occupation.

SELECT 
    c.Occupation,
    p.Product_Category,
    SUM(f.Total_Amount) AS total_sales
FROM fact_sales f
JOIN dim_customer c ON f.Customer_Key = c.Customer_Key
JOIN dim_product p ON f.Product_Key = p.Product_Key
GROUP BY 
    c.Occupation,
    p.Product_Category
ORDER BY 
    c.Occupation,
    p.Product_Category;
    
-- Q4: Total Purchases by Gender and Age Group with Quarterly Trend
-- This query calculates total purchase amounts by customer gender and age group,
-- broken down by quarter for all years in the dataset. Each year is included
-- in the output to show trends over time.

SELECT 
    d.Year,
    d.Quarter,
    c.Gender,
    c.Age,
    SUM(f.Total_Amount) AS total_purchase_amount
FROM fact_sales f
JOIN dim_customer c ON f.Customer_Key = c.Customer_Key
JOIN dim_date d ON f.Date_Key = d.Date_Key
GROUP BY 
    d.Year,
    d.Quarter,
    c.Gender,
    c.Age
ORDER BY 
    d.Year,
    d.Quarter,
    c.Gender,
    c.Age;



-- Q5: Top Occupations by Product Category Sales
-- This query identifies the top 5 customer occupations driving total sales
-- within each product category.

WITH ranked_occupations AS (
    SELECT
        p.Product_Category,
        c.Occupation,
        SUM(f.Total_Amount) AS total_sales,
        RANK() OVER (
            PARTITION BY p.Product_Category
            ORDER BY SUM(f.Total_Amount) DESC
        ) AS sales_rank
    FROM fact_sales f
    JOIN dim_customer c ON f.Customer_Key = c.Customer_Key
    JOIN dim_product p ON f.Product_Key = p.Product_Key
    GROUP BY
        p.Product_Category,
        c.Occupation
)
SELECT *
FROM ranked_occupations
WHERE sales_rank <= 5
ORDER BY
    Product_Category,
    sales_rank;



-- Q6: City Category Performance by Marital Status with Monthly Breakdown
-- This query calculates total purchase amounts by city category and marital status,
-- broken down by month, for the past 6 months from the latest date in the dataset.

SELECT
    d.Year,
    d.Month,
    c.City_Category,
    c.Marital_Status,
    SUM(f.Total_Amount) AS total_purchase_amount
FROM fact_sales f
JOIN dim_customer c ON f.Customer_Key = c.Customer_Key
JOIN dim_date d ON f.Date_Key = d.Date_Key
WHERE d.Date_Key >= (
        SELECT MAX(Date_Key) - INTERVAL 6 MONTH
        FROM dim_date
)
GROUP BY
    d.Year,
    d.Month,
    c.City_Category,
    c.Marital_Status
ORDER BY
    d.Year,
    d.Month,
    c.City_Category,
    c.Marital_Status;




-- Q7: Average Purchase Amount by Stay Duration and Gender
-- This query calculates the average purchase amount per transaction
-- grouped by the number of years a customer has stayed in the current city
-- and their gender.

SELECT
    c.Stay_In_Current_City_Years,
    c.Gender,
    AVG(f.Total_Amount) AS avg_purchase_amount
FROM fact_sales f
JOIN dim_customer c ON f.Customer_Key = c.Customer_Key
GROUP BY
    c.Stay_In_Current_City_Years,
    c.Gender
ORDER BY
    c.Stay_In_Current_City_Years,
    c.Gender;
    
    
    
    -- Q8: Top 5 Revenue-Generating Cities by Product Category
-- This query ranks city categories by total revenue within each product category
-- and selects the top 5 performing cities per category.

WITH ranked_cities AS (
    SELECT
        p.Product_Category,
        c.City_Category,
        SUM(f.Total_Amount) AS total_revenue,
        RANK() OVER (
            PARTITION BY p.Product_Category
            ORDER BY SUM(f.Total_Amount) DESC
        ) AS revenue_rank
    FROM fact_sales f
    JOIN dim_customer c ON f.Customer_Key = c.Customer_Key
    JOIN dim_product p ON f.Product_Key = p.Product_Key
    GROUP BY
        p.Product_Category,
        c.City_Category
)
SELECT *
FROM ranked_cities
WHERE revenue_rank <= 5
ORDER BY
    Product_Category,
    revenue_rank;



-- Q9: Monthly Sales Growth by Product Category
-- This query calculates month-over-month sales growth percentage
-- for each product category in the current year (latest year in dataset).

WITH monthly_sales AS (
    SELECT
        p.Product_Category,
        d.Year,
        d.Month,
        SUM(f.Total_Amount) AS total_sales
    FROM fact_sales f
    JOIN dim_product p ON f.Product_Key = p.Product_Key
    JOIN dim_date d ON f.Date_Key = d.Date_Key
    WHERE d.Year = (SELECT MAX(Year) FROM dim_date)  -- latest year
    GROUP BY
        p.Product_Category,
        d.Year,
        d.Month
)
SELECT
    Product_Category,
    Year,
    Month,
    total_sales,
    LAG(total_sales) OVER (
        PARTITION BY Product_Category
        ORDER BY Month
    ) AS previous_month_sales,
    CASE 
        WHEN LAG(total_sales) OVER (PARTITION BY Product_Category ORDER BY Month) IS NULL THEN NULL
        ELSE ROUND(
            (total_sales - LAG(total_sales) OVER (PARTITION BY Product_Category ORDER BY Month))
            / LAG(total_sales) OVER (PARTITION BY Product_Category ORDER BY Month) * 100, 2
        )
    END AS mom_sales_growth_pct
FROM monthly_sales
ORDER BY
    Product_Category,
    Month;



-- Q10: Weekend vs. Weekday Sales by Age Group (All Years)
-- This query calculates total sales per customer age group,
-- comparing weekends versus weekdays for each year in the dataset.

SELECT
    d.Year,
    c.Age,
    CASE 
        WHEN d.Day_of_Week IN ('Saturday', 'Sunday') THEN 'Weekend'
        ELSE 'Weekday'
    END AS day_type,
    SUM(f.Total_Amount) AS total_sales
FROM fact_sales f
JOIN dim_customer c ON f.Customer_Key = c.Customer_Key
JOIN dim_date d ON f.Date_Key = d.Date_Key
GROUP BY
    d.Year,
    c.Age,
    day_type
ORDER BY
    d.Year,
    c.Age,
    day_type;


-- Q11: Top Revenue-Generating Products on Weekdays and Weekends with Monthly Drill-Down
-- This query identifies the top 5 products by total revenue for each month of a specified year,
-- split into Weekday and Weekend sales.

WITH product_monthly AS (
    SELECT
        d.Year,
        d.Month,
        CASE 
            WHEN d.Day_of_Week IN ('Saturday', 'Sunday') THEN 'Weekend'
            ELSE 'Weekday'
        END AS day_type,
        p.Product_ID,
        p.Product_Category,
        SUM(f.Total_Amount) AS total_revenue
    FROM fact_sales f
    JOIN dim_product p ON f.Product_Key = p.Product_Key
    JOIN dim_date d ON f.Date_Key = d.Date_Key
    WHERE d.Year = 2018  -- specify the year you want
    GROUP BY
        d.Year,
        d.Month,
        day_type,
        p.Product_ID,
        p.Product_Category
)
, ranked_products AS (
    SELECT
        *,
        RANK() OVER (
            PARTITION BY Year, Month, day_type
            ORDER BY total_revenue DESC
        ) AS revenue_rank
    FROM product_monthly
)
SELECT *
FROM ranked_products
WHERE revenue_rank <= 5
ORDER BY
    Year,
    Month,
    day_type,
    revenue_rank;
    
    
    
-- Q12: Trend Analysis of Store Revenue Growth Rate Quarterly for 2017
-- This query calculates the quarter-over-quarter revenue growth rate for each store.
-- It aggregates total revenue per store per quarter, then computes the growth rate
-- using LAG() to compare each quarter with its previous quarter for the year 2017.

WITH store_quarterly AS (
    SELECT
        d.year,
        d.quarter,
        s.Store_Key,
        s.storeID,
        s.storeName,
        SUM(f.Total_Amount) AS total_revenue
    FROM fact_sales f
    JOIN dim_store s ON f.Store_Key = s.Store_Key
    JOIN dim_date d ON f.Date_Key = d.Date_Key
    WHERE d.year = 2017
    GROUP BY
        d.year,
        d.quarter,
        s.Store_Key,
        s.storeID,
        s.storeName
),
growth_calc AS (
    SELECT
        year,
        quarter,
        Store_Key,
        storeID,
        storeName,
        total_revenue,
        LAG(total_revenue) OVER (
            PARTITION BY Store_Key
            ORDER BY quarter
        ) AS previous_quarter_revenue
    FROM store_quarterly
)
SELECT
    year,
    quarter,
    Store_Key,
    storeID,
    storeName,
    total_revenue,
    previous_quarter_revenue,
    CASE
        WHEN previous_quarter_revenue IS NULL THEN NULL
        ELSE ROUND(
            (total_revenue - previous_quarter_revenue) 
            / previous_quarter_revenue * 100,
            2
        )
    END AS quarterly_growth_rate_pct
FROM growth_calc
ORDER BY
    Store_Key,
    quarter;


-- Q13: Detailed Supplier Sales Contribution by Store and Product Name
-- This query calculates the total sales contribution of each supplier for each product in each store.
-- The results are grouped by store, then supplier, and then product name.

SELECT
    s.storeID,
    s.storeName,
    sup.supplierID,
    sup.supplierName,
    p.Product_ID,
    p.Product_Category,
    p.Price,
    SUM(f.Total_Amount) AS total_sales
FROM fact_sales f
JOIN dim_store s ON f.Store_Key = s.Store_Key
JOIN dim_supplier sup ON f.Supplier_Key = sup.Supplier_Key
JOIN dim_product p ON f.Product_Key = p.Product_Key
GROUP BY
    s.storeID,
    s.storeName,
    sup.supplierID,
    sup.supplierName,
    p.Product_ID,
    p.Product_Category,
    p.Price
ORDER BY
    s.storeID,
    sup.supplierID,
    p.Product_ID;



-- Q14: Seasonal Analysis of Product Sales Using Dynamic Drill-Down
-- This query calculates total sales for each product, broken down by seasonal periods.
-- Seasons are defined as:
--   Spring: March (3), April (4), May (5)
--   Summer: June (6), July (7), August (8)
--   Fall: September (9), October (10), November (11)
--   Winter: December (12), January (1), February (2)

SELECT
    p.Product_ID,
    p.Product_Category,
    p.Price,
    CASE
        WHEN d.month IN (3, 4, 5) THEN 'Spring'
        WHEN d.month IN (6, 7, 8) THEN 'Summer'
        WHEN d.month IN (9, 10, 11) THEN 'Fall'
        ELSE 'Winter'
    END AS Season,
    SUM(f.Total_Amount) AS total_sales
FROM fact_sales f
JOIN dim_product p ON f.Product_Key = p.Product_Key
JOIN dim_date d ON f.Date_Key = d.Date_Key
GROUP BY
    p.Product_ID,
    p.Product_Category,
    p.Price,
    Season
ORDER BY
    p.Product_ID,
    Season;


-- Q15: Store-Wise and Supplier-Wise Monthly Revenue Volatility
-- This query calculates month-to-month revenue volatility for each store and supplier pair
-- Volatility is measured as percentage change in revenue from the previous month.

WITH monthly_revenue AS (
    SELECT
        s.Store_Key,
        s.storeID,
        s.storeName,
        sup.Supplier_Key,
        sup.supplierID,
        sup.supplierName,
        d.year,
        d.month,
        SUM(f.Total_Amount) AS total_revenue
    FROM fact_sales f
    JOIN dim_store s ON f.Store_Key = s.Store_Key
    JOIN dim_supplier sup ON f.Supplier_Key = sup.Supplier_Key
    JOIN dim_date d ON f.Date_Key = d.Date_Key
    GROUP BY
        s.Store_Key,
        s.storeID,
        s.storeName,
        sup.Supplier_Key,
        sup.supplierID,
        sup.supplierName,
        d.year,
        d.month
),
revenue_volatility AS (
    SELECT
        Store_Key,
        storeID,
        storeName,
        Supplier_Key,
        supplierID,
        supplierName,
        year,
        month,
        total_revenue,
        LAG(total_revenue) OVER (
            PARTITION BY Store_Key, Supplier_Key
            ORDER BY year, month
        ) AS previous_month_revenue
    FROM monthly_revenue
)
SELECT
    Store_Key,
    storeID,
    storeName,
    Supplier_Key,
    supplierID,
    supplierName,
    year,
    month,
    total_revenue,
    previous_month_revenue,
    CASE
        WHEN previous_month_revenue IS NULL THEN NULL
        ELSE ROUND(
            (total_revenue - previous_month_revenue) 
            / previous_month_revenue * 100,
            2
        )
    END AS revenue_volatility_pct
FROM revenue_volatility
ORDER BY
    Store_Key,
    Supplier_Key,
    year,
    month;


-- Q16: Top 5 Products Purchased Together Across Multiple Orders (lighter version)
-- Self-join approach, avoids heavy CTE

SELECT
    p1.Product_ID AS Product1,
    p2.Product_ID AS Product2,
    p1.Product_Category AS Product1_Category,
    p2.Product_Category AS Product2_Category,
    COUNT(DISTINCT f1.Order_ID) AS co_purchase_count
FROM fact_sales f1
JOIN fact_sales f2
    ON f1.Order_ID = f2.Order_ID
   AND f1.Product_Key < f2.Product_Key  -- avoid self-pairs & duplicates
JOIN dim_product p1 ON f1.Product_Key = p1.Product_Key
JOIN dim_product p2 ON f2.Product_Key = p2.Product_Key
GROUP BY
    f1.Product_Key,
    f2.Product_Key
ORDER BY co_purchase_count DESC
LIMIT 5;


-- Q17: Yearly Revenue Trends by Store, Supplier, and Product with ROLLUP
-- This query aggregates yearly revenue using ROLLUP to provide hierarchical totals
-- from product level up to store-level totals.

SELECT
    s.storeID,
    s.storeName,
    sup.supplierID,
    sup.supplierName,
    p.Product_ID,
    p.Product_Category,
    d.year,
    SUM(f.Total_Amount) AS total_revenue
FROM fact_sales f
JOIN dim_store s ON f.Store_Key = s.Store_Key
JOIN dim_supplier sup ON f.Supplier_Key = sup.Supplier_Key
JOIN dim_product p ON f.Product_Key = p.Product_Key
JOIN dim_date d ON f.Date_Key = d.Date_Key
GROUP BY
    s.storeID,
    s.storeName,
    sup.supplierID,
    sup.supplierName,
    p.Product_ID,
    p.Product_Category,
    d.year WITH ROLLUP
ORDER BY
    s.storeID,
    sup.supplierID,
    p.Product_ID,
    d.year;


-- Q18: Revenue and Volume-Based Sales Analysis for Each Product for H1 and H2
-- This query calculates total revenue and quantity sold per product, split by H1 (Jan-Jun), H2 (Jul-Dec), and total year.

SELECT
    p.Product_ID,
    p.Product_Category,
    SUM(CASE WHEN d.month BETWEEN 1 AND 6 THEN f.Total_Amount ELSE 0 END) AS revenue_H1,
    SUM(CASE WHEN d.month BETWEEN 7 AND 12 THEN f.Total_Amount ELSE 0 END) AS revenue_H2,
    SUM(f.Total_Amount) AS revenue_yearly,
    SUM(CASE WHEN d.month BETWEEN 1 AND 6 THEN f.Quantity ELSE 0 END) AS quantity_H1,
    SUM(CASE WHEN d.month BETWEEN 7 AND 12 THEN f.Quantity ELSE 0 END) AS quantity_H2,
    SUM(f.Quantity) AS quantity_yearly
FROM fact_sales f
JOIN dim_product p ON f.Product_Key = p.Product_Key
JOIN dim_date d ON f.Date_Key = d.Date_Key
GROUP BY
    p.Product_ID,
    p.Product_Category
ORDER BY
    p.Product_ID;


-- Q19: Identify High Revenue Spikes in Product Sales and Highlight Outliers
-- This query calculates the daily average sales per product and flags days where revenue exceeds twice the average.

WITH daily_sales AS (
    SELECT
        p.Product_ID,
        p.Product_Category,
        d.full_date,
        SUM(f.Total_Amount) AS total_sales
    FROM fact_sales f
    JOIN dim_product p ON f.Product_Key = p.Product_Key
    JOIN dim_date d ON f.Date_Key = d.Date_Key
    GROUP BY
        p.Product_ID,
        p.Product_Category,
        d.full_date
),
product_avg AS (
    SELECT
        Product_ID,
        Product_Category,
        AVG(total_sales) AS avg_daily_sales
    FROM daily_sales
    GROUP BY Product_ID, Product_Category
)
SELECT
    ds.Product_ID,
    ds.Product_Category,
    ds.full_date,
    ds.total_sales,
    pa.avg_daily_sales,
    CASE
        WHEN ds.total_sales > 2 * pa.avg_daily_sales THEN 'Spike'
        ELSE 'Normal'
    END AS sales_flag
FROM daily_sales ds
JOIN product_avg pa ON ds.Product_ID = pa.Product_ID
ORDER BY ds.Product_ID, ds.full_date;

-- Q20: Create a view STORE_QUARTERLY_SALES for optimized quarterly sales analysis

CREATE OR REPLACE VIEW STORE_QUARTERLY_SALES AS
SELECT
    s.Store_Key,
    s.storeID,
    s.storeName,
    d.year,
    d.quarter,
    SUM(f.Total_Amount) AS total_quarterly_sales
FROM fact_sales f
JOIN dim_store s ON f.Store_Key = s.Store_Key
JOIN dim_date d ON f.Date_Key = d.Date_Key
GROUP BY
    s.Store_Key,
    s.storeID,
    s.storeName,
    d.year,
    d.quarter
ORDER BY
    s.storeName,
    d.year,
    d.quarter;


