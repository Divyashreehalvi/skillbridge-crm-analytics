-- Query 5: Peak Bottleneck Check
-- Analyze ticket volume and SLA breaches by day and hour.
-- Report ticket creation times in India Standard Time.
-- SLA calculations include resolved tickets only.

WITH ticket_performance AS (
  SELECT
    ticket_id,

    FORMAT_TIMESTAMP(
      '%A', created_at, 'Asia/Kolkata'
    ) AS day_of_week,

    EXTRACT(
      DAYOFWEEK FROM created_at
      AT TIME ZONE 'Asia/Kolkata'
    ) AS day_number,

    EXTRACT(
      HOUR FROM created_at
      AT TIME ZONE 'Asia/Kolkata'
    ) AS hour_of_day,

    CASE
      WHEN resolved_at IS NULL
        OR sla_target_hours IS NULL
        OR sla_target_hours <= 0 THEN NULL

      WHEN TIMESTAMP_DIFF(
        resolved_at, created_at, SECOND
      ) / 3600.0 > sla_target_hours THEN 1

      ELSE 0
    END AS sla_breached

  FROM `skillbridge-crm-analytics.skillbridge_crm.support_tickets`
  WHERE created_at IS NOT NULL
)

SELECT
  day_of_week,
  hour_of_day,

  COUNT(*) AS total_tickets,

  COUNT(sla_breached) AS resolved_tickets,

  COUNTIF(sla_breached = 1) AS breached_tickets,

  ROUND(
    100 * SAFE_DIVIDE(
      COUNTIF(sla_breached = 1),
      COUNT(sla_breached)
    ), 2
  ) AS sla_breach_pct,

  ROUND(
    100 * SAFE_DIVIDE(
      COUNTIF(sla_breached = 0),
      COUNT(sla_breached)
    ), 2
  ) AS sla_compliance_pct

FROM ticket_performance

GROUP BY day_of_week, day_number, hour_of_day

ORDER BY total_tickets DESC, sla_breach_pct DESC;