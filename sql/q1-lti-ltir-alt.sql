WITH flagged AS (                                   
    SELECT substr(delivery_date, 1, 4) AS year,     
           substr(delivery_date, 1, 7) AS month,    
           CASE WHEN incident LIKE 'Incident with%'
                THEN 1 ELSE 0 END AS 'LTI'            
    FROM deliveries
),
monthly AS (                                        
    SELECT year, month,
           COUNT(*) AS deliveries,                 
           SUM(lti) AS lti                          
    FROM flagged
    GROUP BY year, month
)
SELECT a.month,                                     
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
JOIN monthly AS b                                   
  ON b.year  = a.year                               
 AND b.month <= a.month                             
GROUP BY a.month, a.deliveries, a.lti               
ORDER BY a.month;