-- 01_daily_snapshot.sql
-- Purpose: Download counts for pandas, polars and duckdb on a single day.
-- Note: Uses 3 days ago because the most recent day may be incomplete.
-- Cost: about 0.5 GB scanned per day of data.

SELECT
  file.project AS package,
  COUNT(*) AS downloads
FROM `bigquery-public-data.pypi.file_downloads`
WHERE DATE(timestamp) = DATE_SUB(CURRENT_DATE(), INTERVAL 3 DAY)
  AND file.project IN ('pandas', 'polars', 'duckdb')
GROUP BY package
ORDER BY downloads DESC;
