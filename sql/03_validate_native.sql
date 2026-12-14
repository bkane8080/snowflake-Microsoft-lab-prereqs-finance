USE ROLE ACCOUNTADMIN;
USE WAREHOUSE CROSSLAB_FINANCE_G01_WH;
SELECT 'DemoOperatingSpend' AS table_name, COUNT(*) AS rows_read, 864 AS expected_rows,
  COUNT(CASE WHEN MonthStart IS NULL OR LocationId IS NULL OR SpendCategory IS NULL OR CurrencyCode IS NULL OR BudgetAmount IS NULL OR ActualAmount IS NULL THEN 1 END) AS null_rows,
  COUNT(*) - (SELECT COUNT(*) FROM (SELECT MonthStart, LocationId, SpendCategory, CurrencyCode FROM CROSSLAB_FINANCE_G01.KIT.DemoOperatingSpend GROUP BY MonthStart, LocationId, SpendCategory, CurrencyCode) k) AS duplicate_keys
FROM CROSSLAB_FINANCE_G01.KIT.DemoOperatingSpend;

SELECT 'DimSpendMonth' AS table_name, COUNT(*) AS rows_read, 24 AS expected_rows,
  COUNT(CASE WHEN MonthStart IS NULL OR YearMonth IS NULL OR CalendarYear IS NULL OR CalendarQuarter IS NULL OR MonthNumber IS NULL THEN 1 END) AS null_rows,
  COUNT(*) - (SELECT COUNT(*) FROM (SELECT MonthStart FROM CROSSLAB_FINANCE_G01.KIT.DimSpendMonth GROUP BY MonthStart) k) AS duplicate_keys
FROM CROSSLAB_FINANCE_G01.KIT.DimSpendMonth;

SELECT 'DimSpendMonth' AS dimension_name, COUNT(*) AS unmatched_fact_rows FROM CROSSLAB_FINANCE_G01.KIT.DemoOperatingSpend f LEFT JOIN CROSSLAB_FINANCE_G01.KIT.DimSpendMonth d ON f.MonthStart = d.MonthStart WHERE d.MonthStart IS NULL;

SELECT 'DimSpendLocation' AS table_name, COUNT(*) AS rows_read, 6 AS expected_rows,
  COUNT(CASE WHEN LocationId IS NULL OR LocationName IS NULL THEN 1 END) AS null_rows,
  COUNT(*) - (SELECT COUNT(*) FROM (SELECT LocationId FROM CROSSLAB_FINANCE_G01.KIT.DimSpendLocation GROUP BY LocationId) k) AS duplicate_keys
FROM CROSSLAB_FINANCE_G01.KIT.DimSpendLocation;

SELECT 'DimSpendLocation' AS dimension_name, COUNT(*) AS unmatched_fact_rows FROM CROSSLAB_FINANCE_G01.KIT.DemoOperatingSpend f LEFT JOIN CROSSLAB_FINANCE_G01.KIT.DimSpendLocation d ON f.LocationId = d.LocationId WHERE d.LocationId IS NULL;

SELECT 'DimSpendCategory' AS table_name, COUNT(*) AS rows_read, 6 AS expected_rows,
  COUNT(CASE WHEN SpendCategory IS NULL THEN 1 END) AS null_rows,
  COUNT(*) - (SELECT COUNT(*) FROM (SELECT SpendCategory FROM CROSSLAB_FINANCE_G01.KIT.DimSpendCategory GROUP BY SpendCategory) k) AS duplicate_keys
FROM CROSSLAB_FINANCE_G01.KIT.DimSpendCategory;

SELECT 'DimSpendCategory' AS dimension_name, COUNT(*) AS unmatched_fact_rows FROM CROSSLAB_FINANCE_G01.KIT.DemoOperatingSpend f LEFT JOIN CROSSLAB_FINANCE_G01.KIT.DimSpendCategory d ON f.SpendCategory = d.SpendCategory WHERE d.SpendCategory IS NULL;

SELECT 'DimSpendCurrency' AS table_name, COUNT(*) AS rows_read, 1 AS expected_rows,
  COUNT(CASE WHEN CurrencyCode IS NULL OR CurrencyName IS NULL THEN 1 END) AS null_rows,
  COUNT(*) - (SELECT COUNT(*) FROM (SELECT CurrencyCode FROM CROSSLAB_FINANCE_G01.KIT.DimSpendCurrency GROUP BY CurrencyCode) k) AS duplicate_keys
FROM CROSSLAB_FINANCE_G01.KIT.DimSpendCurrency;

SELECT 'DimSpendCurrency' AS dimension_name, COUNT(*) AS unmatched_fact_rows FROM CROSSLAB_FINANCE_G01.KIT.DemoOperatingSpend f LEFT JOIN CROSSLAB_FINANCE_G01.KIT.DimSpendCurrency d ON f.CurrencyCode = d.CurrencyCode WHERE d.CurrencyCode IS NULL;

-- Expected: {"location": "LO04", "category": "Energy & Utilities", "overspend": "40369.14", "category_gap": "26048.51"}
WITH scoped AS (
  SELECT * FROM CROSSLAB_FINANCE_G01.KIT.DemoOperatingSpend WHERE MonthStart >= DATE '2026-07-01' AND MonthStart < DATE '2026-10-01' AND CurrencyCode = 'USD'
), top_location AS (
  SELECT LocationId, SUM(ActualAmount - BudgetAmount) AS overspend
  FROM scoped GROUP BY LocationId
  HAVING SUM(ActualAmount - BudgetAmount) > 0
  ORDER BY overspend DESC, LocationId LIMIT 1
), categories AS (
  SELECT s.SpendCategory, SUM(s.ActualAmount - s.BudgetAmount) AS category_gap
  FROM scoped s JOIN top_location t ON s.LocationId = t.LocationId
  GROUP BY s.SpendCategory HAVING SUM(s.ActualAmount - s.BudgetAmount) > 0
  ORDER BY category_gap DESC, s.SpendCategory LIMIT 1
)
SELECT t.LocationId AS location, c.SpendCategory AS category, t.overspend, c.category_gap
FROM top_location t CROSS JOIN categories c;
