WITH y AS (
    SELECT substr(delivery_date, 1, 4) AS year,
           COUNT(*) AS n,                                                  -- deliveries
           SUM(CASE WHEN incident LIKE 'Incident with%' THEN 1 ELSE 0 END) AS k  -- LTIs
    FROM deliveries
    GROUP BY year
),
w AS (
    SELECT year, n, k, 1.0 * k / n AS p, 1.96 AS z    -- z = 1.96 for 95 %
    FROM y
)
SELECT year, n, k,
       ROUND(100 * p, 2) AS ltir_pct,
       ROUND(100 * (p + z*z/(2*n) - z * sqrt(p*(1-p)/n + z*z/(4.0*n*n))) / (1 + z*z/n), 2) AS low_95_pct,
       ROUND(100 * (p + z*z/(2*n) + z * sqrt(p*(1-p)/n + z*z/(4.0*n*n))) / (1 + z*z/n), 2) AS high_95_pct
FROM w;