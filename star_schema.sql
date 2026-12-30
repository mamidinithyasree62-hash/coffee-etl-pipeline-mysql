-- Active: 1797228890983@@localhost@3306@coffee_analytics
USE coffee_analytics;

-- Drop in reverse dependency order so you can re-run this script anytime
DROP TABLE IF EXISTS fact_coffee_sales;
DROP TABLE IF EXISTS dim_coffee;
DROP TABLE IF EXISTS dim_payment;
DROP TABLE IF EXISTS dim_date;

-- 1. Dimension: Coffee
CREATE TABLE dim_coffee (
    coffee_id INT AUTO_INCREMENT PRIMARY KEY,
    coffee_name VARCHAR(100) NOT NULL UNIQUE
);

INSERT INTO dim_coffee (coffee_name)
SELECT DISTINCT coffee_name
FROM raw_coffee_sales
WHERE coffee_name IS NOT NULL
ORDER BY coffee_name;

-- 2. Dimension: Payment
CREATE TABLE dim_payment (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    cash_type VARCHAR(20) NOT NULL,
    card VARCHAR(100) NOT NULL,
    UNIQUE KEY uq_payment (cash_type, card)
);

INSERT INTO dim_payment (cash_type, card)
SELECT DISTINCT cash_type, card
FROM raw_coffee_sales
ORDER BY cash_type, card;

-- 3. Dimension: Date
CREATE TABLE dim_date (
    date DATE PRIMARY KEY,
    year INT NOT NULL,
    month INT NOT NULL,
    month_name VARCHAR(20) NOT NULL,
    day_of_week VARCHAR(20) NOT NULL,
    is_weekend BOOLEAN NOT NULL
);

INSERT INTO dim_date (date, year, month, month_name, day_of_week, is_weekend)
SELECT DISTINCT
    date,
    YEAR(date),
    MONTH(date),
    MONTHNAME(date),
    DAYNAME(date),
    CASE WHEN DAYOFWEEK(date) IN (1, 7) THEN 1 ELSE 0 END
FROM raw_coffee_sales
WHERE date IS NOT NULL
ORDER BY date;

-- 4. Fact: Coffee Sales
CREATE TABLE fact_coffee_sales (
    sale_id INT AUTO_INCREMENT PRIMARY KEY,
    date DATE NOT NULL,
    datetime DATETIME NOT NULL,
    coffee_id INT NOT NULL,
    payment_id INT NOT NULL,
    money DECIMAL(10, 2) NOT NULL,
    source_file VARCHAR(20) NOT NULL,
    FOREIGN KEY (date) REFERENCES dim_date(date),
    FOREIGN KEY (coffee_id) REFERENCES dim_coffee(coffee_id),
    FOREIGN KEY (payment_id) REFERENCES dim_payment(payment_id)
);

INSERT INTO fact_coffee_sales (date, datetime, coffee_id, payment_id, money, source_file)
SELECT
    r.date,
    r.datetime,
    c.coffee_id,
    p.payment_id,
    r.money,
    r.source_file
FROM raw_coffee_sales r
JOIN dim_coffee c
    ON r.coffee_name = c.coffee_name
JOIN dim_payment p
    ON r.cash_type = p.cash_type
    AND r.card = p.card;

-- 5. Verify row counts & total revenue match raw_coffee_sales
SELECT 'raw_coffee_sales' AS table_name, COUNT(*) AS row_count, ROUND(SUM(money), 2) AS total_revenue
FROM raw_coffee_sales
UNION ALL
SELECT 'fact_coffee_sales', COUNT(*), ROUND(SUM(money), 2)
FROM fact_coffee_sales;