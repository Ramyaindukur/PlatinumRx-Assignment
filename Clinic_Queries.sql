-- Q1: Find the revenue we got from each sales channel in a given year (2021)

SELECT sales_channel, SUM(amount) AS revenue
FROM clinic_sales
WHERE YEAR(datetime) = 2021
GROUP BY sales_channel;


-- Q2: Find top 10 most valuable customers for 2021

SELECT uid, SUM(amount) AS total_spent
FROM clinic_sales
WHERE YEAR(datetime) = 2021
GROUP BY uid
ORDER BY total_spent DESC
LIMIT 10;


-- Q3: Month-wise revenue, expense, profit, and status for 2021
WITH revenue_monthly AS (
  SELECT DATE_FORMAT(datetime, '%Y-%m') AS month, SUM(amount) AS revenue
  FROM clinic_sales
  WHERE YEAR(datetime) = 2021
  GROUP BY month
),
expense_monthly AS (
  SELECT DATE_FORMAT(datetime, '%Y-%m') AS month, SUM(amount) AS expense
  FROM expenses
  WHERE YEAR(datetime) = 2021
  GROUP BY month
)
SELECT 
  r.month,
  COALESCE(r.revenue, 0) AS revenue,
  COALESCE(e.expense, 0) AS expense,
  COALESCE(r.revenue, 0) - COALESCE(e.expense, 0) AS profit,
  CASE WHEN COALESCE(r.revenue, 0) - COALESCE(e.expense, 0) >= 0 THEN 'Profitable' ELSE 'Not Profitable' END AS status
FROM revenue_monthly r
LEFT JOIN expense_monthly e ON r.month = e.month
ORDER BY r.month;


-- Q4: For each city find the most profitable clinic for a given month (2021-09)
WITH clinic_profit AS (
  SELECT 
    c.city,
    c.cid,
    c.clinic_name,
    COALESCE(SUM(cs.amount), 0) AS revenue,
    COALESCE(SUM(e.amount), 0) AS expense,
    COALESCE(SUM(cs.amount), 0) - COALESCE(SUM(e.amount), 0) AS profit
  FROM clinics c
  LEFT JOIN clinic_sales cs ON c.cid = cs.cid 
    AND DATE_FORMAT(cs.datetime, '%Y-%m') = '2021-09'
  LEFT JOIN expenses e ON c.cid = e.cid 
    AND DATE_FORMAT(e.datetime, '%Y-%m') = '2021-09'
  GROUP BY c.city, c.cid, c.clinic_name
),
ranked_clinics AS (
  SELECT *,
    ROW_NUMBER() OVER (PARTITION BY city ORDER BY profit DESC) AS rn
  FROM clinic_profit
)
SELECT city, cid, clinic_name, profit
FROM ranked_clinics
WHERE rn = 1;


-- Q5: For each state find the second least profitable clinic for a given month (2021-09)
WITH clinic_profit AS (
  SELECT 
    c.state,
    c.cid,
    c.clinic_name,
    COALESCE(SUM(cs.amount), 0) AS revenue,
    COALESCE(SUM(e.amount), 0) AS expense,
    COALESCE(SUM(cs.amount), 0) - COALESCE(SUM(e.amount), 0) AS profit
  FROM clinics c
  LEFT JOIN clinic_sales cs ON c.cid = cs.cid 
    AND DATE_FORMAT(cs.datetime, '%Y-%m') = '2021-09'
  LEFT JOIN expenses e ON c.cid = e.cid 
    AND DATE_FORMAT(e.datetime, '%Y-%m') = '2021-09'
  GROUP BY c.state, c.cid, c.clinic_name
),
ranked_clinics AS (
  SELECT *,
    ROW_NUMBER() OVER (PARTITION BY state ORDER BY profit ASC) AS rn
  FROM clinic_profit
)
SELECT state, cid, clinic_name, profit
FROM ranked_clinics
WHERE rn = 2;
