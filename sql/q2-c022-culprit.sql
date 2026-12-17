SELECT CASE WHEN customer = 'Customer 022'           THEN '1. Customer 022'
            WHEN nc_additional_raw IN ('NC', 'Yes')  THEN '2. Other customers, NC delivery'
            ELSE                                          '3. Everything else'
       END AS sub1,                                                    
       COUNT(*) AS Deliveries,
       SUM(CASE WHEN incident LIKE 'Incident with%' THEN 1 ELSE 0 END) AS 'LTI',
       ROUND(100.0 * SUM(CASE WHEN incident LIKE 'Incident with%' THEN 1 ELSE 0 END)
             / COUNT(*), 2) AS 'LTIR %',                             
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM deliveries), 1)
             AS 'Share of Deliveries',                                    
       ROUND(100.0 * SUM(CASE WHEN incident LIKE 'Incident with%' THEN 1 ELSE 0 END)
             / (SELECT COUNT(*) FROM deliveries WHERE incident LIKE 'Incident with%'), 1)
             AS 'Share of LTIs'                                           
FROM deliveries
GROUP BY sub1
ORDER BY sub1;