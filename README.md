# SkillBridge CRM Analytics

## Project Overview

An end-to-end SaaS CRM migration, rollout governance
and operations analytics capstone for SkillBridge India,
a fictional Bengaluru-based EdTech organization.

This repository contains eight SQL business analyses
developed and executed using Google BigQuery to support
data-driven sales, customer support and retention decisions.

## Business Objectives

- Analyze sales pipeline conversion and performance.
- Evaluate lead source effectiveness and revenue growth.
- Monitor support SLA compliance and operational bottlenecks.
- Assess agent performance across working shifts.
- Track first response time trends.
- Identify high-value customers at potential churn risk.

## Tools and Technologies

- Google BigQuery Sandbox
- GoogleSQL
- Microsoft Excel
- GitHub

## Dataset Overview

The project uses a synthetic relational dataset designed
to simulate realistic CRM and support operations.

| Table | Records |
|---|---:|
| customers | 2,000 |
| deals | 3,000 |
| support_tickets | 12,000 |
| agents | 40 |
| Total | 17,040 |

Reporting period: December 2025 to November 2026.

## Data Validation

- Primary key uniqueness validation
- Foreign key relationship validation
- Reporting period verification
- Deal value validation
- Ticket timestamp consistency checks
- SLA target and CSAT score validation

## SQL Business Analyses

| No. | Analysis | SQL File |
|---|---|---|
| 01 | Conversion Funnel | [View SQL](01_conversion_funnel.sql) |
| 02 | Channel ROI | [View SQL](02_channel_roi.sql) |
| 03 | Monthly Revenue Growth | [View SQL](03_monthly_revenue_growth.sql) |
| 04 | SLA Breach Analysis | [View SQL](04_sla_breach_analysis.sql) |
| 05 | Peak Bottleneck Check | [View SQL](05_peak_bottleneck_check.sql) |
| 06 | Agent Leaderboard | [View SQL](06_agent_leaderboard.sql) |
| 07 | Rolling Performance Trend | [View SQL](07_rolling_performance_trend.sql) |
| 08 | Churn-Risk Identification | [View SQL](08_churn_risk_identification.sql) |

## Key Business Findings

### Sales Performance

- 3,000 deals analyzed.
- 811 closed-won deals.
- Closed-deal win rate: 68.21%.
- Total closed-won deal value: INR 38,712,500.
- April 2026 recorded the highest monthly closed-won
  deal value of INR 4,312,000.

### Support Operations

- 12,000 resolved support tickets analyzed.
- Overall SLA compliance: 67.21%.
- Overall SLA breach rate: 32.79%.
- Billing recorded the highest category-level
  SLA breach rate of 42.71%.
- Monday at 2 PM IST was the busiest weekly time slot,
  with 146 tickets and a 48.63% SLA breach rate.

### Agent Performance

- 15 support agents ranked across three shifts.
- Fastest average resolution time: 21.07 hours.
- Shift-wise rankings based on resolution time and CSAT.

### First Response Performance

- Seven-day rolling FRT analyzed across 91 days.
- Lowest rolling FRT: 1.98 hours.
- Highest rolling FRT: 2.63 hours.
- November month-end rolling FRT: 2.24 hours.

### Customer Retention

- 559 Premium and Enterprise customers evaluated.
- Five customers identified as potential churn risks.
- Flagged customers experienced 17 SLA breaches
  across 20 resolved tickets.

## SQL Skills Demonstrated

- JOIN operations
- GROUP BY and HAVING
- CASE expressions
- Common Table Expressions (CTEs)
- Aggregate functions
- GROUPING SETS
- Window functions
- DENSE_RANK()
- ROW_NUMBER()
- LAG()
- Rolling averages
- Date and timestamp functions
- SAFE_DIVIDE()

## Business Recommendations

- Improve sales follow-up and pipeline monitoring.
- Investigate billing-related SLA breaches.
- Review support staffing during peak Monday hours.
- Encourage agent knowledge sharing and peer mentoring.
- Initiate proactive retention outreach for flagged customers.

## How to Run

1. Create a Google BigQuery project and dataset.
2. Import the four relational tables using compatible schemas.
3. Update the project and dataset references in the SQL files.
4. Execute each query using GoogleSQL in BigQuery Studio.

The source datasets are not included in this repository.

## Analytical Assumptions and Limitations

- All records are synthetic and intended for portfolio use.
- Funnel drop-off is estimated from current deal stages,
  rather than historical stage transitions.
- Channel performance uses win rate and deal value as
  indicators because marketing cost data is unavailable.
- SLA breaches are calculated using resolution time
  for eligible resolved tickets.
- Time-based support analysis uses IST.
- Premium and Enterprise are treated as high-value plans.
- Churn risk is rule-based and does not represent
  confirmed churn or a predictive model.

## Project Status

- Project Planning and Rollout Governance: Completed
- CRM Implementation and UAT: Completed
- BigQuery SQL Analysis: Completed
- Power BI Executive Dashboard: In Progress
- Business Insights Memo: Pending
- Portfolio Packaging: Pending

## Author

Divyashree Halvi

This repository forms part of the SkillBridge CRM
Implementation, Governance and Operations Analytics
Portfolio.
