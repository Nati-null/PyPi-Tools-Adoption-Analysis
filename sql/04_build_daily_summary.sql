-- 04_build_daily_summary.sql
-- Purpose: One-time build of a daily summary table for pandas, polars and duckdb.
-- Each row = downloads on one day for one combination of installer, CI flag,
-- Python version, OS and country.
-- Why: Every later analysis query reads this small table instead of the full
-- public PyPI dataset, so exploring trends costs megabytes instead of hundreds of GB.
-- Columns support three angles:
--   - Trends: download_date, package
--   - Noise / cleaning: installer (mirrors, uv vs pip), is_ci (automated builds)
--   - Who uses what: python_version, os, country_code
-- Range: 2024-01-01 up to 3 days before the run date (recent days may be incomplete).
-- Cost: 718.4 GB scanned (run once on 2026-11-30). Do NOT re-run casually:
-- CREATE OR REPLACE rebuilds the table and repeats the full scan.
-- Note: country_code is where the download request came from, which is often a
-- cloud server or CI runner, not the user's location. Treat it as a rough signal.

CREATE OR REPLACE TABLE `pypi-analysis-516316.pypi_analysis.daily_downloads`
PARTITION BY download_date AS
SELECT
  DATE(timestamp)                                   AS download_date,
  file.project                                      AS package,
  details.installer.name                            AS installer,
  details.ci                                        AS is_ci,
  REGEXP_EXTRACT(details.python, r'^(\d+\.\d+)')    AS python_version,  -- "3.11.4" -> "3.11"
  details.system.name                               AS os,
  country_code,
  COUNT(*)                                          AS downloads
FROM `bigquery-public-data.pypi.file_downloads`
WHERE timestamp >= TIMESTAMP('2024-01-01')
  AND timestamp <  TIMESTAMP(DATE_SUB(CURRENT_DATE(), INTERVAL 3 DAY))
  AND file.project IN ('pandas', 'polars', 'duckdb')
GROUP BY download_date, package, installer, is_ci, python_version, os, country_code;
