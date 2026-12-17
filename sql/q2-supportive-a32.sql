WITH monthly AS (
    SELECT substr(delivery_date, 1, 7) AS month,
           100.0 * SUM(CASE WHEN incident LIKE 'Incident with%' THEN 1 ELSE 0 END)
                 / COUNT(*) AS ltir_pct
    FROM deliveries
    GROUP BY month
)
SELECT COUNT(*) AS months,
       SUM(CASE WHEN ltir_pct <= 0.46 THEN 1 ELSE 0 END) AS months_at_or_below_046,
       ROUND(MIN(ltir_pct), 2) AS best_month_pct
FROM monthly;