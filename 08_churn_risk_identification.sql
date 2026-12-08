-- Query 8: Churn-Risk Identification
-- Identify high-value customers with at least
-- three SLA-breached tickets in the last 60 days.
-- High-value plans: Premium and Enterprise.
-- Reporting period: October 2 to November 30, 2026.

WITH ticket_performance AS (
  SELECT
    ticket_id,
    customer_id,
    created_at,
    sla_target_hours,

    TIMESTAMP_DIFF(
      resolved_at, created_at, SECOND
    ) / 3600.0 AS resolution_hours,

    CASE
      WHEN TIMESTAMP_DIFF(
        resolved_at, created_at, SECOND
      ) / 3600.0 > sla_target_hours THEN 1
      ELSE 0
    END AS sla_breached

  FROM `skillbridge-crm-analytics.skillbridge_crm.support_tickets`

  WHERE resolved_at IS NOT NULL
    AND created_at IS NOT NULL
    AND sla_target_hours > 0
    AND DATE(created_at, 'Asia/Kolkata')
        BETWEEN '2026-10-02' AND '2026-11-30'
),

customer_risk AS (
  SELECT
    c.customer_id,
    c.city,
    c.segment,
    c.plan_type,

    COUNT(t.ticket_id) AS total_resolved_tickets,

    SUM(t.sla_breached) AS sla_breached_tickets,

    ROUND(
      100 * SAFE_DIVIDE(
        SUM(t.sla_breached),
        COUNT(t.ticket_id)
      ), 2
    ) AS sla_breach_pct,

    ROUND(
      AVG(t.resolution_hours), 2
    ) AS avg_resolution_hours,

    MAX(
      CASE
        WHEN t.sla_breached = 1
        THEN DATE(t.created_at, 'Asia/Kolkata')
      END
    ) AS latest_breached_ticket_date

  FROM `skillbridge-crm-analytics.skillbridge_crm.customers` c

  INNER JOIN ticket_performance t
    ON c.customer_id = t.customer_id

  WHERE c.plan_type IN ('Premium', 'Enterprise')

  GROUP BY
    c.customer_id,
    c.city,
    c.segment,
    c.plan_type

  HAVING SUM(t.sla_breached) >= 3
)

SELECT
  ROW_NUMBER() OVER (
    ORDER BY
      sla_breached_tickets DESC,
      CASE
        WHEN plan_type = 'Enterprise' THEN 1
        ELSE 2
      END,
      sla_breach_pct DESC,
      customer_id
  ) AS outreach_priority_rank,

  customer_id,
  city,
  segment,
  plan_type,
  total_resolved_tickets,
  sla_breached_tickets,
  sla_breach_pct,
  avg_resolution_hours,
  latest_breached_ticket_date,

  'Potential Churn Risk' AS risk_status

FROM customer_risk

ORDER BY outreach_priority_rank;