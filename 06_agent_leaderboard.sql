-- Query 6: Agent Leaderboard
-- Rank support agents within each shift.
-- Lower resolution time and higher CSAT are preferred.

WITH agent_performance AS (
  SELECT
    a.agent_id,
    a.agent_name,
    a.team,
    a.shift,

    COUNT(t.ticket_id) AS resolved_tickets,

    AVG(
      TIMESTAMP_DIFF(
        t.resolved_at, t.created_at, SECOND
      ) / 3600.0
    ) AS avg_resolution_hours,

    AVG(t.csat_score) AS avg_csat_score,

    COUNT(t.csat_score) AS rated_tickets

  FROM `skillbridge-crm-analytics.skillbridge_crm.agents` a

  INNER JOIN
    `skillbridge-crm-analytics.skillbridge_crm.support_tickets` t
    ON a.agent_id = t.agent_id

  WHERE t.resolved_at IS NOT NULL
    AND t.created_at IS NOT NULL

  GROUP BY
    a.agent_id,
    a.agent_name,
    a.team,
    a.shift
),

agent_rankings AS (
  SELECT
    *,

    DENSE_RANK() OVER (
      PARTITION BY shift
      ORDER BY avg_resolution_hours ASC
    ) AS resolution_rank,

    CASE
      WHEN avg_csat_score IS NOT NULL THEN
        DENSE_RANK() OVER (
          PARTITION BY shift
          ORDER BY avg_csat_score DESC NULLS LAST
        )
    END AS csat_rank

  FROM agent_performance
)

SELECT
  agent_id,
  agent_name,
  team,
  shift,
  resolved_tickets,
  ROUND(avg_resolution_hours, 2)
    AS avg_resolution_hours,
  ROUND(avg_csat_score, 2)
    AS avg_csat_score,
  rated_tickets,
  resolution_rank,
  csat_rank

FROM agent_rankings

ORDER BY shift, resolution_rank, csat_rank;