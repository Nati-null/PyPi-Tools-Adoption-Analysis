-- 02_installer_breakdown.sql
-- Purpose: Which tools (pip, uv, poetry, mirrors, etc.) download each package.
-- Why: Mirroring tools and automated installers can inflate raw download counts.
-- Cost: about 0.67 GB scanned for one day of data.

SELECT
  file.project AS package,
  details.installer.name AS installer,
  COUNT(*) AS downloads
FROM `bigquery-public-data.pypi.file_downloads`
WHERE DATE(timestamp) = DATE_SUB(CURRENT_DATE(), INTERVAL 3 DAY)
  AND file.project IN ('pandas', 'polars', 'duckdb')
GROUP BY package, installer
ORDER BY package, downloads DESC;
