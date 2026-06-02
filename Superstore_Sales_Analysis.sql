USE maven_sql;

DESCRIBE train;
SELECT COUNT(*) FROM train t;

/* Checking for missing data -> no data is missing */
SELECT
  ROUND((SUM(CASE WHEN `Sales` IS NULL THEN 1 ELSE 0 END) / COUNT(*)) * 100, 2) AS Sales_missing_perc,
  ROUND((SUM(CASE WHEN `Order Date` IS NULL THEN 1 ELSE 0 END) / COUNT(*)) * 100, 2) AS Order_Date_missing_perc,
  ROUND((SUM(CASE WHEN `Product ID` IS NULL THEN 1 ELSE 0 END) / COUNT(*)) * 100, 2) AS Product_ID_missing_perc,
  ROUND((SUM(CASE WHEN `Customer ID` IS NULL THEN 1 ELSE 0 END) / COUNT(*)) * 100, 2) AS Customer_ID_missing_perc,
  ROUND((SUM(CASE WHEN `Region` IS NULL THEN 1 ELSE 0 END) / COUNT(*)) * 100, 2) AS Region_missing_perc
FROM train;



/* Revenue breakdown by category, sub-category and product 
   FINDINGS: 
   			Categories: FURNITURE, OFFICE SUPPLIES, TECHNOLOGY
   			Sub-catergories: PHONES, CHAIRS AND STORAGE
   Check which technology products generates highest product sales
 * FINDING: Canon imageCLASS 2200 Advanced Copier, Cisco TelePresence System EX90 Videoconferencing Unit, etc.
 */
SELECT ROUND(SUM(sales), 2) AS total_sales FROM train;
SELECT Category, ROUND(SUM(Sales), 2) cat_total_sales FROM train t
GROUP BY Category;

SELECT `Sub-Category`, ROUND(SUM(Sales), 2) AS total_sales_sc
FROM train
GROUP BY `Sub-Category`
ORDER BY total_sales_sc DESC;

SELECT `Product Name`, ROUND(SUM(Sales), 2) AS Product_Sales FROM train
WHERE Category = 'Technology'
GROUP BY `Product Name`
ORDER BY Product_Sales DESC
LIMIT 5;


/* Identifying top-performing regions and high-value customers 
 * FINDINGS: 
 	West region has the highest total sales
 	Top spenders: Sean Miller, Tamara Chand, Raymond Buch etc. 
 	Frequent spender: Emily Phan, Chloris Kastenmsidt etc.*/

SELECT
	Region,
	ROUND(SUM(Sales), 2) AS reg_total_sales
FROM
	train t
GROUP BY
	Region
ORDER BY
	reg_total_sales DESC;


SELECT `Customer Name`, ROUND(SUM(SALES), 2) AS total_spent FROM train
GROUP BY `Customer Name`
ORDER BY total_spent DESC
LIMIT 15;

SELECT `Customer Name`, COUNT(DISTINCT `Order ID`) AS Order_Count, ROUND(SUM(Sales), 2) AS Total_Spent FROM train
GROUP BY `Customer Name`
HAVING Order_Count > 5
ORDER BY Order_Count DESC;


/* Checking Monthly revenue trends to find seasonality*/

SELECT 
    EXTRACT(YEAR FROM STR_TO_DATE(`Order Date`, '%d/%m/%Y')) AS Sales_Year,
    EXTRACT(MONTH FROM STR_TO_DATE(`Order Date`, '%d/%m/%Y')) AS Sales_Month,
    ROUND(SUM(Sales), 2) AS Monthly_Revenue
FROM train
WHERE STR_TO_DATE(`Order Date`, '%d/%m/%Y') IS NOT NULL
GROUP BY Sales_Year, Sales_Month
ORDER BY Sales_Year, Sales_Month;


/* Verifying shipping efficiency*/

 /* Which shipping mode is actually the fastest?
  * FINDING: Same date shipping is fastest */

SELECT `Ship Mode`,
    ROUND(AVG(DATEDIFF(
        STR_TO_DATE(`Ship Date`, '%d/%m/%Y'), 
        STR_TO_DATE(`Order Date`, '%d/%m/%Y')
    )), 1) AS avg_days_to_ship
FROM train
WHERE `Ship Date` IS NOT NULL AND `Order Date` IS NOT NULL
GROUP BY `Ship Mode`
ORDER BY avg_days_to_ship ASC;

/* Same-day shipping success rates:
 	INSIGHT: 4.46% of 'same day' orders are shipped on the following day, they tend to be in the West region and the office supplies category */


SELECT 
    COUNT(*) AS total_same_day_orders,
    SUM(CASE WHEN DATEDIFF(STR_TO_DATE(`Ship Date`, '%d/%m/%Y'), STR_TO_DATE(`Order Date`, '%d/%m/%Y')) = 0 THEN 1 ELSE 0 END) AS shipped_on_time,
    SUM(CASE WHEN DATEDIFF(STR_TO_DATE(`Ship Date`, '%d/%m/%Y'), STR_TO_DATE(`Order Date`, '%d/%m/%Y')) > 0 THEN 1 ELSE 0 END) AS shipped_late,
    ROUND((SUM(CASE WHEN DATEDIFF(STR_TO_DATE(`Ship Date`, '%d/%m/%Y'), STR_TO_DATE(`Order Date`, '%d/%m/%Y')) = 0 THEN 1 ELSE 0 END) / COUNT(*)) * 100, 2) AS success_rate_perc
FROM train
WHERE `Ship Mode` = 'Same Day';

SELECT 
    Region, 
    COUNT(*) AS late_orders
FROM train
WHERE `Ship Mode` = 'Same Day'
AND DATEDIFF(STR_TO_DATE(`Ship Date`, '%d/%m/%Y'), STR_TO_DATE(`Order Date`, '%d/%m/%Y')) > 0
GROUP BY Region
ORDER BY late_orders DESC;

SELECT 
    Category, 
    COUNT(*) AS late_orders
FROM train
WHERE `Ship Mode` = 'Same Day'
AND DATEDIFF(STR_TO_DATE(`Ship Date`, '%d/%m/%Y'), STR_TO_DATE(`Order Date`, '%d/%m/%Y')) > 0
GROUP BY Category
ORDER BY late_orders DESC;