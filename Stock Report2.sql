CREATE database stocks_report;
use stocks_report;
CREATE TABLE stocks (
    stock_symbol VARCHAR(10),
    date varchar(50),
    open DECIMAL(12,4),
    close DECIMAL(12,4),
    high DECIMAL(12,4),
    low DECIMAL(12,4),
    volume BIGINT,
    sma DECIMAL(12,4),
    ema DECIMAL(12,4),
    rsi DECIMAL(12,4),
    market_cap DECIMAL(20,2)
);

-- Data Preprocessing
ALTER TABLE stocks
ADD COLUMN date_clean DATE;

UPDATE stocks
SET date_clean =
CASE
    WHEN date LIKE '%/%'
        THEN STR_TO_DATE(date, '%m/%d/%Y')
    ELSE
        STR_TO_DATE(date, '%Y-%m-%d')
END;

SELECT
    stock_symbol,
    DATE_FORMAT(date_clean, '%d/%m/%y') AS formatted_date
FROM stocks;

ALTER TABLE stocks DROP COLUMN date;
ALTER TABLE stocks CHANGE date_clean date DATE;

ALTER TABLE stocks
CHANGE date_clean date DATE;

SELECT * FROM stocks;

-- Important Queries
-- Q1. What is the latest closing price for each stock?
SELECT s.stock_symbol,
       s.date,
       s.close
FROM stocks s
JOIN (
    SELECT stock_symbol, MAX(date) AS max_date
    FROM stocks
    GROUP BY stock_symbol
) t
ON s.stock_symbol = t.stock_symbol
AND s.date = t.max_date;

-- Q2. What is the average closing price of each stock?
SELECT
    stock_symbol,
    ROUND(AVG(close), 2) AS avg_close_price
FROM stocks
GROUP BY stock_symbol
ORDER BY avg_close_price DESC;

-- Q3. Which stocks reached the highest price historically?
SELECT
    stock_symbol,
    MAX(high) AS highest_price
FROM stocks
GROUP BY stock_symbol
ORDER BY highest_price DESC;

-- Q4. What is the daily price change for each stock?
SELECT
    stock_symbol,
    date,
    close - open AS daily_price_change
FROM stocks
ORDER BY date;

-- Q5. Which are the top 5 highest trading volume days?
SELECT
    stock_symbol,
    date,
    volume
FROM stocks
ORDER BY volume DESC
LIMIT 5;


-- RSI Range
SELECT MIN(rsi) AS min_rsi,
       MAX(rsi) AS max_rsi
FROM stocks;

-- Q6. Which stocks are overbought based on RSI?
SELECT
    stock_symbol,
    date,
    rsi
FROM stocks
WHERE rsi > 70
ORDER BY rsi DESC;

-- Q7. Which stocks are oversold based on RSI (<30)?
SELECT
    stock_symbol,
    date,
    close,
    AVG(close) OVER (
        PARTITION BY stock_symbol
        ORDER BY date
        ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    ) AS moving_avg_7d
FROM stocks;

-- Q9. What is the day-to-day change in closing price?
SELECT
    stock_symbol,
    date,
    close,
    close - LAG(close) OVER (
        PARTITION BY stock_symbol
        ORDER BY date
    ) AS prev_day_change
FROM stocks;

-- Q10. Rank stocks by market capitalization
SELECT
    stock_symbol,
    date,
    market_cap,
    RANK() OVER (ORDER BY market_cap DESC) AS market_cap_rank
FROM stocks;