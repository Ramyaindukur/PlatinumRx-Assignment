-- Q1: For every user in the system, get the user_id and last booked room_no

SELECT b.user_id, b.room_no
FROM bookings b
WHERE b.booking_date = (
    SELECT MAX(booking_date) 
    FROM bookings b2 
    WHERE b2.user_id = b.user_id
);


-- Q2: Get booking_id and total billing amount of every booking created in November, 2021

SELECT bc.booking_id, SUM(bc.item_quantity * i.item_rate) AS total_billing
FROM booking_commercials bc
JOIN items i ON bc.item_id = i.item_id
JOIN bookings b ON bc.booking_id = b.booking_id
WHERE YEAR(bc.bill_date) = 2021 AND MONTH(bc.bill_date) = 11
GROUP BY bc.booking_id;


-- Q3: Get bill_id and bill amount of all the bills raised in October, 2021 having bill amount >1000

SELECT bc.bill_id, SUM(bc.item_quantity * i.item_rate) AS bill_amount
FROM booking_commercials bc
JOIN items i ON bc.item_id = i.item_id
WHERE YEAR(bc.bill_date) = 2021 AND MONTH(bc.bill_date) = 10
GROUP BY bc.bill_id
HAVING bill_amount > 1000;


-- Q4: Determine the most ordered and least ordered item of each month of year 2021
WITH monthly_item_orders AS (
  SELECT
    DATE_FORMAT(bc.bill_date, '%Y-%m') AS month,
    bc.item_id,
    SUM(bc.item_quantity) AS total_quantity,
    ROW_NUMBER() OVER (PARTITION BY DATE_FORMAT(bc.bill_date, '%Y-%m') ORDER BY SUM(bc.item_quantity) DESC) AS rn_desc,
    ROW_NUMBER() OVER (PARTITION BY DATE_FORMAT(bc.bill_date, '%Y-%m') ORDER BY SUM(bc.item_quantity) ASC) AS rn_asc
  FROM booking_commercials bc
  WHERE YEAR(bc.bill_date) = 2021
  GROUP BY DATE_FORMAT(bc.bill_date, '%Y-%m'), bc.item_id
)
SELECT 
  month,
  MAX(CASE WHEN rn_desc = 1 THEN item_id END) AS most_ordered_item,
  MAX(CASE WHEN rn_asc = 1 THEN item_id END) AS least_ordered_item
FROM monthly_item_orders
GROUP BY month;


-- Q5: Find the customers with the second highest bill value of each month of year 2021
WITH monthly_bills AS (
  SELECT 
    b.user_id,
    DATE_FORMAT(bc.bill_date, '%Y-%m') AS month,
    bc.bill_id,
    SUM(bc.item_quantity * i.item_rate) AS bill_amount,
    ROW_NUMBER() OVER (PARTITION BY DATE_FORMAT(bc.bill_date, '%Y-%m') ORDER BY SUM(bc.item_quantity * i.item_rate) DESC) AS rn
  FROM booking_commercials bc
  JOIN items i ON bc.item_id = i.item_id
  JOIN bookings b ON bc.booking_id = b.booking_id
  WHERE YEAR(bc.bill_date) = 2021
  GROUP BY b.user_id, DATE_FORMAT(bc.bill_date, '%Y-%m'), bc.bill_id
)
SELECT user_id, month, bill_id, bill_amount
FROM monthly_bills
WHERE rn = 2;