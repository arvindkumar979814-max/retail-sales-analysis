

select * from retail_sales

-- First 10 rows
SELECT * FROM retail_sales
LIMIT 10;

-- Total rows
SELECT COUNT(*) FROM retail_sales;

-- Duplicate transaction IDs
SELECT transactions_id, COUNT(*)
FROM retail_sales
GROUP BY transactions_id
HAVING COUNT(*) > 1;

-- Missing values
SELECT
    COUNT(*) FILTER (WHERE age IS NULL) AS missing_age,
    COUNT(*) FILTER (WHERE gender IS NULL) AS missing_gender,
    COUNT(*) FILTER (WHERE total_sale IS NULL) AS missing_sales
FROM retail_sales;

-- remove in messing value

DELETE FROM retail_sales
WHERE age IS NULL
   OR gender IS NULL
   OR total_sale IS NULL;

-- Remove extra spaces
UPDATE retail_sales
SET gender = TRIM(gender),
    category = TRIM(category);

-- Standardize text
UPDATE retail_sales
SET gender = INITCAP(LOWER(TRIM(gender))),
    category = INITCAP(LOWER(TRIM(category)));

-- Delete rows missing essential data
DELETE FROM retail_sales
WHERE transactions_id, IS NULL
   OR sale_date IS NULL;

-- Check invalid values
SELECT *
FROM retail_sales
WHERE age < 0
   OR quantiy < 0
   OR price_per_unit < 0
   OR total_sale < 0;



-- Overall sales summary
SELECT
    COUNT(*) AS total_transactions,
    SUM(total_sale) AS total_sales,
    ROUND(AVG(total_sale), 2) AS average_sales,
    MAX(total_sale) AS highest_sale,
    MIN(total_sale) AS lowest_sale
FROM retail_sales;

-- Category-wise sales
SELECT
    category,
    SUM(total_sale) AS total_sales,
    ROUND(AVG(total_sale), 2) AS average_sales
FROM retail_sales
GROUP BY category
ORDER BY total_sales DESC;

-- Gender-wise sales
SELECT
    gender,
    COUNT(*) AS total_transactions,
    SUM(total_sale) AS total_sales
FROM retail_sales
GROUP BY gender;

-- Monthly sales
SELECT
    DATE_TRUNC('month', sale_date)::date AS month,
    SUM(total_sale) AS monthly_sales
FROM retail_sales
WHERE sale_date IS NOT NULL
GROUP BY DATE_TRUNC('month', sale_date)
ORDER BY month;   

-- outlire eda
WITH quartiles AS (
    SELECT
        PERCENTILE_CONT(0.25)
            WITHIN GROUP (ORDER BY total_sale) AS q1,
        PERCENTILE_CONT(0.75)
            WITHIN GROUP (ORDER BY total_sale) AS q3
    FROM retail_sales
    WHERE total_sale IS NOT NULL
)
SELECT r.*
FROM retail_sales r
CROSS JOIN quartiles q
WHERE r.total_sale < q.q1 - 1.5 * (q.q3 - q.q1)
   OR r.total_sale > q.q3 + 1.5 * (q.q3 - q.q1);