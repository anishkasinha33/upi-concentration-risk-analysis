-- UPI risk project: bank queries (PostgreSQL, table: banks, 1,200 rows = 24 months x 50 banks)
-- td_pct = technical decline rate (%). This is the bank-side failure.

-- 1. Check the load worked
SELECT COUNT(*) FROM banks;

-- 2. Weakest banks by average technical decline rate
-- (only banks with at least 10 months of data, so a bank with 2 or 3 months doesn't top the list)
SELECT bank,
       ROUND(AVG(td_pct)::numeric, 2) AS avg_td_pct,
       COUNT(*) AS months
FROM banks
GROUP BY bank
HAVING COUNT(*) >= 10
ORDER BY avg_td_pct DESC
LIMIT 10;

-- 3. Biggest banks by average monthly volume
SELECT bank,
       ROUND(AVG(total_volume_mn)::numeric, 0) AS avg_volume_mn
FROM banks
GROUP BY bank
ORDER BY avg_volume_mn DESC
LIMIT 10;

-- 4. Average failed payments per month (million) = volume x td_pct / 100
SELECT bank,
       ROUND(AVG(total_volume_mn * td_pct / 100)::numeric, 2) AS avg_failed_mn
FROM banks
GROUP BY bank
ORDER BY avg_failed_mn DESC
LIMIT 10;

-- 5. SBI month by month
SELECT month, total_volume_mn, td_pct,
       ROUND((total_volume_mn * td_pct / 100)::numeric, 1) AS failed_mn
FROM banks
WHERE bank = 'State Bank of India'
ORDER BY month;

-- 6. SBI summary: best month, worst month, spread, and bad months (td_pct > 1)
SELECT MIN(td_pct) AS best,
       MAX(td_pct) AS worst,
       ROUND(STDDEV(td_pct)::numeric, 2) AS volatility,
       COUNT(*) FILTER (WHERE td_pct > 1) AS bad_months
FROM banks
WHERE bank = 'State Bank of India';
