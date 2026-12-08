-- Query 7: Rolling Performance Trend
-- Calculate the 7-day rolling average of First Response Time.
-- Reporting period: September to November 2026.
-- Use ticket-weighted averages and IST reporting dates.

WITH daily_performance AS (
  SELECT
    DATE(created_at, 'Asia/Kolkata') AS report_date,

    COUNT(*) AS responded_tickets,

    SUM(
      TIMESTAMP_DIFF(
        first_response_at, created_at, SECOND
      ) / 3600.0
    ) AS total_frt_hours

  FROM `skillbridge-crm-analytics.skillbridge_crm.support_tickets`

  WHERE first_response_at IS NOT NULL
    AND created_at IS NOT NULL
    AND first_response_at >= created_at
    AND DATE(created_at, 'Asia/Kolkata')
        BETWEEN '2026-08-26' AND '2026-11-30'

  GROUP BY report_date
),

date_calendar AS (
  SELECT report_date

  FROM UNNEST(
    GENERATE_DATE_ARRAY(
      DATE '2026-08-26',
      DATE '2026-11-30'
    )
  ) AS report_date
),

daily_summary AS (
  SELECT
    c.report_date,

    COALESCE(d.responded_tickets, 0)
      AS responded_tickets,

    COALESCE(d.total_frt_hours, 0)
      AS total_frt_hours

  FROM date_calendar c

  LEFT JOIN daily_performance d
    ON c.report_date = d.report_date
),

rolling_performance AS (
  SELECT
    report_date,
    responded_tickets,

    SAFE_DIVIDE(
      total_frt_hours,
      responded_tickets
    ) AS daily_avg_frt_hours,

    SUM(responded_tickets) OVER (
      ORDER BY report_date
      ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    ) AS rolling_7day_tickets,

    SAFE_DIVIDE(
      SUM(total_frt_hours) OVER (
        ORDER BY report_date
        ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
      ),
      SUM(responded_tickets) OVER (
        ORDER BY report_date
        ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
      )
    ) AS rolling_7day_avg_frt_hours

  FROM daily_summary
)

SELECT
  report_date,
  responded_tickets,

  ROUND(daily_avg_frt_hours, 2)
    AS daily_avg_frt_hours,

  rolling_7day_tickets,

  ROUND(rolling_7day_avg_frt_hours, 2)
    AS rolling_7day_avg_frt_hours

FROM rolling_performance

WHERE report_date BETWEEN '2026-09-01'
                      AND '2026-11-30'

ORDER BY report_date;