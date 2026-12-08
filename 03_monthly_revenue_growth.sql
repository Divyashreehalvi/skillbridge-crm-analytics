-- Query 3: Monthly Revenue Growth
-- Calculate monthly Closed-Won revenue and MoM growth.
-- Revenue is attributed to the deal closing month.

WITH monthly_revenue AS (
  SELECT
    DATE_TRUNC(closed_date, MONTH) AS revenue_month,
    COUNT(*) AS won_deals,
    SUM(deal_value_inr) AS monthly_revenue_inr
  FROM `skillbridge-crm-analytics.skillbridge_crm.deals`
  WHERE stage = 'Closed Won'
    AND closed_date IS NOT NULL
  GROUP BY revenue_month
),

revenue_comparison AS (
  SELECT
    *,
    LAG(monthly_revenue_inr) OVER (
      ORDER BY revenue_month
    ) AS previous_month_revenue_inr
  FROM monthly_revenue
)

SELECT
  FORMAT_DATE('%Y-%m', revenue_month) AS revenue_month,
  won_deals,
  monthly_revenue_inr,
  previous_month_revenue_inr,

  monthly_revenue_inr - previous_month_revenue_inr
    AS revenue_change_inr,

  ROUND(
    100 * SAFE_DIVIDE(
      monthly_revenue_inr - previous_month_revenue_inr,
      previous_month_revenue_inr
    ), 2
  ) AS mom_growth_pct

FROM revenue_comparison
ORDER BY revenue_month;