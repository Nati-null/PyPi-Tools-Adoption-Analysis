-- 05_monthly_raw_trend.sql
-- Purpose: Raw monthly downloads for pandas, polars and duckdb, before any cleaning.
-- Format: One column per package (wide format), so each package can be plotted
-- as its own line in BigQuery's Visualization tab.
-- Note: Excludes the current month because it is incomplete.
-- Source: daily_downloads summary table (built by 04_build_daily_summary.sql).
-- Cost: a few MB.
--
-- Tip: pandas is roughly 10x larger than the others, so plot polars and duckdb
-- in a separate chart to compare them.
--
-- First findings (raw counts, Jan 2024 - Oct 2026):
--   - polars and duckdb both grew more than 15x, from ~2-4M to ~65-75M per month.
--   - polars led for most of the period; duckdb passed it briefly in early 2025
--     and again in Oct 2026.
--   - Both dropped sharply in Sep 2026. To investigate (installer / CI changes?).

SELECT
  DATE_TRUNC(download_date, MONTH)                 AS month,
  SUM(IF(package = 'pandas', downloads, 0))        AS pandas,
  SUM(IF(package = 'polars', downloads, 0))        AS polars,
  SUM(IF(package = 'duckdb', downloads, 0))        AS duckdb
FROM `pypi-analysis-516316.pypi_analysis.daily_downloads`
WHERE download_date < DATE_TRUNC(CURRENT_DATE(), MONTH)
GROUP BY month
ORDER BY month;
