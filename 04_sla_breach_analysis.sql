-- Query 4: SLA Breach Analysis
-- Calculate resolution SLA breaches by category and priority.
-- Only resolved tickets are included in the calculation.

WITH ticket_performance AS (
  SELECT
    ticket_id,
    category,
    priority,
    sla_target_hours,

    TIMESTAMP_DIFF(
      resolved_at, created_at, SECOND
    ) / 3600.0 AS resolution_hours

  FROM `skillbridge-crm-analytics.skillbridge_crm.support_tickets`
  WHERE resolved_at IS NOT NULL
    AND created_at IS NOT NULL
    AND sla_target_hours > 0
),

sla_status AS (
  SELECT
    *,
    CASE
      WHEN resolution_hours > sla_target_hours
        THEN 1
      ELSE 0
    END AS sla_breached
  FROM ticket_performance
)

SELECT
  CASE
    WHEN GROUPING(s.category) = 1 THEN 'Overall'
    ELSE s.category
  END AS category,

  CASE
    WHEN GROUPING(s.priority) = 1 THEN 'All Priorities'
    ELSE s.priority
  END AS priority,

  COUNT(*) AS total_resolved_tickets,

  COUNTIF(sla_breached = 0) AS sla_met_tickets,

  SUM(sla_breached) AS sla_breached_tickets,

  ROUND(
    100 * SAFE_DIVIDE(
      SUM(sla_breached), COUNT(*)
    ), 2
  ) AS sla_breach_pct,

  ROUND(
    100 * SAFE_DIVIDE(
      COUNTIF(sla_breached = 0), COUNT(*)
    ), 2
  ) AS sla_compliance_pct,

  ROUND(AVG(resolution_hours), 2)
    AS avg_resolution_hours

FROM sla_status AS s

GROUP BY GROUPING SETS (
  (s.category, s.priority),
  (s.category),
  (s.priority),
  ()
)

ORDER BY sla_breach_pct DESC;