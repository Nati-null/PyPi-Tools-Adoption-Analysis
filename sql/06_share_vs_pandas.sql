-- 06_share_vs_pandas.sql
-- Purpose: polars and duckdb monthly downloads as a percentage of pandas.
-- Answers: are they catching up with pandas, and how fast?
-- How to read: polars_pct_of_pandas = 10 means 10 polars downloads for every
-- 100 pandas downloads that month.
-- Note: Excludes the current month because it is incomplete.
-- Source: daily_downloads summary table (built by 04_build_daily_summary.sql).
-- Cost: a few MB.
--
-- Chart tip: BigQuery shows dates in local time (UTC-5), so each month appears
-- as 7:00 p.m. on the last day of the previous month. "30 Sep 2026" = Oct 2026.
--
-- Findings (raw counts, Jan 2024 - Oct 2026):
--   - polars rose from ~2.2% to 9.5% of pandas (more than 4x).
--   - duckdb rose from ~1.3% to 10.7% of pandas (about 8x) and passed polars
--     in Sep 2026.
--   - Together: from ~3.5 to ~20 downloads per 100 pandas downloads.
--   - The Sep 2026 drop in raw downloads barely shows here (polars dips slightly,
--     duckdb keeps rising), so pandas dropped too: a general dip, not a
--     polars/duckdb-specific one.
--   - pandas itself also grew strongly (see 05), so this is faster growth,
--     not replacement: pandas still leads about 5 to 1 over both combined.
--   - To check: duckdb spike around Mar-Apr 2025 (~6.5%) that later fell back.
--     Possibly CI or mirror traffic.

WITH monthly AS (
  SELECT
    DATE_TRUNC(download_date, MONTH)             AS month,
    SUM(IF(package = 'pandas', downloads, 0))    AS pandas,
    SUM(IF(package = 'polars', downloads, 0))    AS polars,
    SUM(IF(package = 'duckdb', downloads, 0))    AS duckdb
  FROM `pypi-analysis-516316.pypi_analysis.daily_downloads`
  WHERE download_date < DATE_TRUNC(CURRENT_DATE(), MONTH)
  GROUP BY month
)
SELECT
  month,
  ROUND(100 * polars / pandas, 1)   AS polars_pct_of_pandas,
  ROUND(100 * duckdb / pandas, 1)   AS duckdb_pct_of_pandas
FROM monthly
ORDER BY month;
