-- 03_ci_share.sql
-- Purpose: Share of downloads flagged as coming from CI (automated build) environments.
-- Note: details.ci only returned TRUE or NULL in the first test, so NULL means
-- "not flagged as CI", not "confirmed human". CI numbers are likely a minimum.
-- Cost: about 0.53 GB scanned for one day of data.

SELECT
  file.project AS package,
  details.ci AS is_ci,
  COUNT(*) AS downloads
FROM `bigquery-public-data.pypi.file_downloads`
WHERE DATE(timestamp) = DATE_SUB(CURRENT_DATE(), INTERVAL 3 DAY)
  AND file.project IN ('pandas', 'polars', 'duckdb')
GROUP BY package, is_ci
ORDER BY package, downloads DESC;
