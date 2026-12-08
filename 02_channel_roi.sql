-- Query 2: Channel ROI
-- Compare sales performance across lead sources.
-- Win rate is calculated using closed deals only.
-- Actual financial ROI requires marketing cost data.

SELECT
  lead_source,
  COUNT(*) AS total_deals,

  COUNTIF(stage = 'Closed Won') AS won_deals,

  COUNTIF(stage = 'Closed Lost') AS lost_deals,

  COUNTIF(
    stage NOT IN ('Closed Won', 'Closed Lost')
  ) AS open_deals,

  ROUND(
    100 * SAFE_DIVIDE(
      COUNTIF(stage = 'Closed Won'),
      COUNTIF(stage IN ('Closed Won', 'Closed Lost'))
    ), 2
  ) AS win_rate_pct,

  ROUND(AVG(deal_value_inr), 2)
    AS avg_deal_value_inr,

  SUM(
    CASE
      WHEN stage = 'Closed Won' THEN deal_value_inr
      ELSE 0
    END
  ) AS closed_won_revenue_inr

FROM `skillbridge-crm-analytics.skillbridge_crm.deals`

GROUP BY lead_source
ORDER BY win_rate_pct DESC;