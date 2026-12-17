SELECT CASE WHEN customer = 'Customer 022' THEN 'Customer 022'
            ELSE 'All other customers' END                       AS Customer_group,
       COUNT(DISTINCT customer)                                   AS Customers,     -- counted, not typed in
       COUNT(*)                                                   AS Deliveries,
       SUM(CASE WHEN incident LIKE 'Incident with%' THEN 1 ELSE 0 END) AS LTI,
       ROUND(100.0 * SUM(CASE WHEN incident LIKE 'Incident with%' THEN 1 ELSE 0 END)
             / COUNT(*), 2)                                       AS 'LTIR %',
       ROUND(100.0 * SUM(CASE WHEN incident LIKE 'Incident with%'
                               AND COALESCE(nc_additional_raw, '') NOT IN ('NC', 'Yes')
                              THEN 1 ELSE 0 END)
             / SUM(CASE WHEN COALESCE(nc_additional_raw, '') NOT IN ('NC', 'Yes')
                        THEN 1 ELSE 0 END), 2)                    AS 'LTIR without NC %',  -- NC deliveries left out
       ROUND(100.0 * SUM(CASE WHEN incident LIKE 'Incident with%' THEN 1 ELSE 0 END)
             / (SELECT COUNT(*) FROM deliveries WHERE incident LIKE 'Incident with%'), 1)
                                                                  AS 'Share of LTIs %'
FROM deliveries
GROUP BY Customer_group
ORDER BY 'LTIR %' DESC;