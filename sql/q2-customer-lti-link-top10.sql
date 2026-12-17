SELECT customer AS 'Customer', 
  COUNT(incident) AS 'All Incidents',
  COUNT(*) AS 'Total Deliveries',
  SUM(CASE WHEN incident LIKE 'Incident with%' THEN 1 ELSE 0 END) AS LTI,
  ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM deliveries), 2) AS 'Customer Delivery Share %',
  ROUND(100.0 * SUM(CASE WHEN incident LIKE 'Incident with%' THEN 1 ELSE 0 END) / NULLIF(COUNT(*), 0), 2) AS 'LTIR %',
  ROUND(100.0 * SUM(CASE WHEN incident LIKE 'Incident with%' THEN 1 ELSE 0 END) / 106, 2) AS 'Share of LTIs %'
FROM deliveries
GROUP BY customer
ORDER BY LTI DESC
LIMIT 10;