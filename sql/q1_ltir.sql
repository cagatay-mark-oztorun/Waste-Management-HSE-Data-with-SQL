WITH flagged AS (                                   -- step 1: one row per delivery, with an LTI flag
    SELECT substr(delivery_date, 1, 4) AS year,     -- '2025'
           substr(delivery_date, 1, 7) AS month,    -- '2025-01'
           CASE WHEN incident IN ('Incident with hospital treatment (>= 1 day lost)',
                                  'Incident with external nursing (< 1 day lost)',
                                  'Incident with local nursing (< 1 day lost)')
                THEN 1 ELSE 0 END AS lti            -- 1 = lost-time incident, 0 = anything else
    FROM deliveries
),
monthly AS (                                        -- step 2: one row per month
    SELECT year, month,
           COUNT(*) AS deliveries,                  -- deliveries in the month
           SUM(lti) AS lti                          -- LTIs in the month
    FROM flagged
    GROUP BY year, month
)
SELECT a.month,                                     -- step 3: monthly + year-to-date
       a.deliveries,
       a.lti,
       ROUND(100.0 * a.lti / a.deliveries, 2)            AS ltir_month_pct,
       SUM(b.deliveries)                                 AS ytd_deliveries,
       SUM(b.lti)                                        AS ytd_lti,
       ROUND(100.0 * SUM(b.lti) / SUM(b.deliveries), 2)  AS ltir_ytd_pct,
       CASE WHEN 100.0 * a.lti / a.deliveries < 0.5
            THEN 'yes' ELSE 'no' END                     AS month_below_goal,
       CASE WHEN 100.0 * SUM(b.lti) / SUM(b.deliveries) < 0.5
            THEN 'yes' ELSE 'no' END                     AS ytd_below_goal
FROM monthly AS a
JOIN monthly AS b                                   -- pair each month with ...
  ON b.year  = a.year                               -- ... every month of the same year
 AND b.month <= a.month                             -- ... up to and including itself
GROUP BY a.month, a.deliveries, a.lti               -- fold the pairs back to one row per month
ORDER BY a.month;