SELECT COUNT(*) AS Deliveries,
       SUM(CASE WHEN incident LIKE 'Incident with%' THEN 1 ELSE 0 END) AS LTIs,
       SUM(CASE WHEN incident IN ('Near miss', 'Unsafe situations')
                THEN 1 ELSE 0 END) AS 'Near Miss, Unsafe',
       SUM(CASE WHEN nc_additional_raw IN ('NC', 'Yes') THEN 1 ELSE 0 END) AS 'NC',
       MIN(delivery_date) AS 'First Delivery',
       MAX(delivery_date) AS 'Last Delivery'
FROM deliveries
WHERE waste_id = '0000305';