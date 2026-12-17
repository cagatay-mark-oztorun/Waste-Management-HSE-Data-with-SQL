WITH plan AS (
    SELECT 8655 AS expected_2026_deliveries,   -- assumption: same volume as 2025
           9    AS lti_so_far,                 -- Jan + Feb 2026 (Task 1)
           1333 AS deliveries_so_far
)
SELECT CAST(0.005 * expected_2026_deliveries AS INTEGER) AS max_lti_for_goal,   -- 43.3 -> 43
       CAST(0.005 * expected_2026_deliveries AS INTEGER) - lti_so_far AS lti_left,
       expected_2026_deliveries - deliveries_so_far AS deliveries_left,
       ROUND(100.0 * (CAST(0.005 * expected_2026_deliveries AS INTEGER) - lti_so_far)
             / (expected_2026_deliveries - deliveries_so_far), 2) AS required_ltir_pct
FROM plan;