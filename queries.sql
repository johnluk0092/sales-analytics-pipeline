-- 1. Top 5 products by revenue
SELECT product_name,
       ROUND(SUM(sales), 2) AS total_revenue
FROM sales
GROUP BY product_name
ORDER BY total_revenue DESC
LIMIT 5;

-- 2. Monthly revenue trend (window function)

SELECT STRFTIME('%Y-%m', order_date) AS month,
	   ROUND(SUM(sales),2) AS monthly_revenue,
	   ROUND(SUM(SUM(sales)) OVER(ORDER BY STRFTIME('%Y-%m', order_date)),2)  AS running_total
FROM sales
GROUP BY month
ORDER BY month ASC;

-- 3. Revenue by region and category (CTE)
WITH region_category AS (
    SELECT region, category, SUM(sales) AS revenue
    FROM sales
    GROUP BY region, category
)
SELECT region, category, ROUND(revenue, 2) AS revenue
FROM region_category
ORDER BY region, revenue DESC;

-- 4. Top 10 customers by revenue
SELECT customer_name,
       ROUND(SUM(sales), 2) AS total_spent,
       COUNT(*) AS orders
FROM sales
GROUP BY customer_name
ORDER BY total_spent DESC
LIMIT 10;

-- 5. Month-over-month growth (LAG window function)
WITH monthly AS (
    SELECT strftime('%Y-%m', order_date) AS month,
           SUM(sales) AS revenue
    FROM sales
    GROUP BY month
)
SELECT month,
       ROUND(revenue, 2) AS revenue,
       ROUND(revenue - LAG(revenue) OVER (ORDER BY month), 2) AS mom_change,
       ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY month))
             / LAG(revenue) OVER (ORDER BY month), 2) AS mom_pct
FROM monthly
ORDER BY month;

-- 6. monthly revenue and the max, min revenue of each month
WITH monthly AS (
    SELECT
        STRFTIME('%Y-%m', order_date) AS month,
        sub_category,
        ROUND(SUM(sales), 2)          AS monthly_revenue
    FROM sales
    GROUP BY STRFTIME('%Y-%m', order_date), sub_category
)
SELECT
    month,
    ROUND(SUM(monthly_revenue), 2) AS monthly_revenue,
    MAX(monthly_revenue)           AS max_revenue,
    (SELECT sub_category FROM monthly m2
      WHERE m2.month = m.month
      ORDER BY m2.monthly_revenue DESC LIMIT 1) AS max_item,
    MIN(monthly_revenue)           AS min_revenue,
    (SELECT sub_category FROM monthly m2
      WHERE m2.month = m.month
      ORDER BY m2.monthly_revenue ASC LIMIT 1)  AS min_item
FROM monthly m
GROUP BY month
ORDER BY month;

-- 7. Monthly sales comparison across years (2015–2018)
-- Pivots rows by month and columns by year for side-by-side comparison

SELECT
    STRFTIME('%m', order_date) AS month_num,
    ROUND(SUM(CASE WHEN STRFTIME('%Y', order_date) = '2015' THEN sales END), 2) AS sales_2015,
    ROUND(SUM(CASE WHEN STRFTIME('%Y', order_date) = '2016' THEN sales END), 2) AS sales_2016,
    ROUND(SUM(CASE WHEN STRFTIME('%Y', order_date) = '2017' THEN sales END), 2) AS sales_2017,
    ROUND(SUM(CASE WHEN STRFTIME('%Y', order_date) = '2018' THEN sales END), 2) AS sales_2018
FROM sales
GROUP BY month_num
ORDER BY month_num;

-- 8. Year-over-Year (YoY) monthly percentage change
-- Formula: (Current Year - Previous Year) * 100.0 / Current Year

WITH yearly AS (
    SELECT
        STRFTIME('%m', order_date) AS month_num,
        SUM(CASE WHEN STRFTIME('%Y', order_date) = '2015' THEN sales END) AS y2015,
        SUM(CASE WHEN STRFTIME('%Y', order_date) = '2016' THEN sales END) AS y2016,
        SUM(CASE WHEN STRFTIME('%Y', order_date) = '2017' THEN sales END) AS y2017,
        SUM(CASE WHEN STRFTIME('%Y', order_date) = '2018' THEN sales END) AS y2018
    FROM sales
    GROUP BY month_num
)
SELECT
    month_num,
    --ROUND(y2015, 2) AS sales_2015,
    --ROUND(y2016, 2) AS sales_2016,
    ROUND((y2016 - y2015) * 100.0 / y2016, 2) AS pct_diff_2016_vs_2015,
    --ROUND(y2017, 2) AS sales_2017,
    ROUND((y2017 - y2016) * 100.0 / y2017, 2) AS pct_diff_2017_vs_2016,
    --ROUND(y2018, 2) AS sales_2018,
    ROUND((y2018 - y2017) * 100.0 / y2018, 2) AS pct_diff_2018_vs_2017
FROM yearly
ORDER BY month_num;


--9. Top 3 products per month/year with rank, sub_category, and % share of total sales
-- Note: "sale * 100.0 / count(sale)" uses COUNT(sales) as denominator per your formula
WITH monthly_sales AS (
    SELECT
        STRFTIME('%Y-%m', order_date) AS month_year,
        STRFTIME('%m', order_date) AS month_num,
        STRFTIME('%Y', order_date) AS year_num,
        product_name,
        sub_category,
        SUM(sales) AS total_sale
    FROM sales
    GROUP BY month_year, product_name
),
ranked AS (
    SELECT
        month_year,
        month_num,
        year_num,
        product_name,
        sub_category,
        total_sale,
        ROW_NUMBER() OVER (PARTITION BY month_year ORDER BY total_sale DESC) AS rn,
        COUNT(total_sale) OVER (PARTITION BY month_year) AS month_count,
        SUM(total_sale) OVER (PARTITION BY month_year) AS month_total
    FROM monthly_sales
)
SELECT
    month_year,
    MAX(CASE WHEN rn = 1 THEN product_name END) AS first_product_name,
    MAX(CASE WHEN rn = 1 THEN sub_category END) AS first_category,
    ROUND(MAX(CASE WHEN rn = 1 THEN total_sale * 100.0 / month_total END), 2) AS first_place_pct,
    MAX(CASE WHEN rn = 2 THEN product_name END) AS second_product_name,
    MAX(CASE WHEN rn = 2 THEN sub_category END) AS second_category,
    ROUND(MAX(CASE WHEN rn = 2 THEN total_sale * 100.0 / month_total END), 2) AS second_place_pct,
    MAX(CASE WHEN rn = 3 THEN product_name END) AS third_product_name,
    MAX(CASE WHEN rn = 3 THEN sub_category END) AS third_category,
    ROUND(MAX(CASE WHEN rn = 3 THEN total_sale * 100.0 / month_total END), 2) AS third_place_pct
FROM ranked
WHERE rn <= 3
GROUP BY month_year
ORDER BY month_year;

-- 10. Top 3 products per YEAR with rank, sub_category, and % share of yearly sales
WITH yearly_sales AS (
    SELECT
        STRFTIME('%Y', order_date) AS year_num,
        product_name,
        sub_category,
        SUM(sales) AS total_sale
    FROM sales
    GROUP BY year_num, product_name
),
ranked AS (
    SELECT
        year_num,
        product_name,
        sub_category,
        total_sale,
        ROW_NUMBER() OVER (PARTITION BY year_num ORDER BY total_sale DESC) AS rn,
        SUM(total_sale) OVER (PARTITION BY year_num) AS year_total
    FROM yearly_sales
)
SELECT
    year_num,
    MAX(CASE WHEN rn = 1 THEN product_name END) AS first_product_name,
    MAX(CASE WHEN rn = 1 THEN sub_category END) AS first_category,
    ROUND(MAX(CASE WHEN rn = 1 THEN total_sale * 100.0 / year_total END), 2) AS first_place_pct,
    MAX(CASE WHEN rn = 2 THEN product_name END) AS second_product_name,
    MAX(CASE WHEN rn = 2 THEN sub_category END) AS second_category,
    ROUND(MAX(CASE WHEN rn = 2 THEN total_sale * 100.0 / year_total END), 2) AS second_place_pct,
    MAX(CASE WHEN rn = 3 THEN product_name END) AS third_product_name,
    MAX(CASE WHEN rn = 3 THEN sub_category END) AS third_category,
    ROUND(MAX(CASE WHEN rn = 3 THEN total_sale * 100.0 / year_total END), 2) AS third_place_pct
FROM ranked
WHERE rn <= 3
GROUP BY year_num
ORDER BY year_num;


--11. Lowest-selling product per month/year with sub_category and % share of total sales
-- Uses ROW_NUMBER ascending to pick the minimum-sale product
WITH monthly_sales AS (
    SELECT
        STRFTIME('%Y-%m', order_date) AS month_year,
        STRFTIME('%m', order_date) AS month_num,
        STRFTIME('%Y', order_date) AS year_num,
        product_name,
        sub_category,
        SUM(sales) AS total_sale
    FROM sales
    GROUP BY month_year, product_name
),
ranked AS (
    SELECT
        month_year,
        month_num,
        year_num,
        product_name,
        sub_category,
        total_sale,
        ROW_NUMBER() OVER (PARTITION BY month_year ORDER BY total_sale ASC) AS rn,
        SUM(total_sale) OVER (PARTITION BY month_year) AS month_total
    FROM monthly_sales
)
SELECT
    month_year,
    product_name AS fproduct_name,
    sub_category AS category,
    ROUND(total_sale * 100.0 / month_total, 2) AS least_sale_pct
FROM ranked
WHERE rn = 1
ORDER BY month_year;


--12. Year-over-Year % of Sales by Segment
-- Shows sales per segment per year and each segment's share of that year's total
WITH yearly_segment AS (
    SELECT
        STRFTIME('%Y', order_date) AS year_num,
        segment,
        SUM(sales) AS total_sale
    FROM sales
    GROUP BY year_num, segment
),
yearly_total AS (
    SELECT
        year_num,
        SUM(total_sale) AS year_total_sale
    FROM yearly_segment
    GROUP BY year_num
)
SELECT
    s.year_num,
    s.segment,
    ROUND(s.total_sale, 2) AS segment_sales,
    ROUND(s.total_sale * 100.0 / t.year_total_sale, 2) AS segment_pct_of_year
FROM yearly_segment s
JOIN yearly_total t ON s.year_num = t.year_num
ORDER BY s.year_num, s.segment;


-- 13. Year-over-Year % of Sales by Region
-- Shows sales per region per year and each region's share of that year's total
WITH yearly_region AS (
    SELECT
        STRFTIME('%Y', order_date) AS year_num,
        region,
        SUM(sales) AS total_sale
    FROM sales
    GROUP BY year_num, region
),
yearly_total AS (
    SELECT
        year_num,
        SUM(total_sale) AS year_total_sale
    FROM yearly_region
    GROUP BY year_num
)
SELECT
    r.year_num,
    r.region,
    ROUND(r.total_sale, 2) AS region_sales,
    ROUND(r.total_sale * 100.0 / t.year_total_sale, 2) AS region_pct_of_year
FROM yearly_region r
JOIN yearly_total t ON r.year_num = t.year_num
ORDER BY r.year_num, r.region;

SELECT * FROM sales;