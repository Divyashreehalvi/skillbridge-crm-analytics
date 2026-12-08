-- Query 1: Conversion Funnel
-- Analyze deal count, value and estimated stage drop-off.
-- Historical stage transitions are not available.

WITH stage_summary AS (
  SELECT
    stage,
    CASE stage
      WHEN 'New Lead' THEN 1
      WHEN 'Qualified' THEN 2
      WHEN 'Demo Scheduled' THEN 3
      WHEN 'Proposal Sent' THEN 4
      WHEN 'Closed Won' THEN 5
      WHEN 'Closed Lost' THEN 6
    END AS stage_order,
    COUNT(*) AS deal_count,
    SUM(deal_value_inr) AS total_deal_value_inr
  FROM `skillbridge-crm-analytics.skillbridge_crm.deals`
  GROUP BY stage
),

funnel AS (
  SELECT *,
    CASE
      WHEN stage_order <= 4 THEN
        SUM(deal_count) OVER (
          ORDER BY stage_order
          ROWS BETWEEN CURRENT ROW
          AND UNBOUNDED FOLLOWING
        )
      WHEN stage = 'Closed Won' THEN deal_count
    END AS estimated_deals_reached
  FROM stage_summary
),

comparison AS (
  SELECT *,
    LAG(estimated_deals_reached) OVER (
      ORDER BY stage_order
    ) AS previous_stage_count
  FROM funnel
)

SELECT
  stage,
  deal_count,
  total_deal_value_inr,
  estimated_deals_reached,
  CASE
    WHEN stage_order BETWEEN 2 AND 5 THEN
      ROUND(
        100 * SAFE_DIVIDE(
          previous_stage_count - estimated_deals_reached,
          previous_stage_count
        ), 2
      )
  END AS estimated_drop_off_pct
FROM comparison
ORDER BY stage_order;