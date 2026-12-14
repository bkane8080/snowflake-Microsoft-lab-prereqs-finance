USE ROLE ACCOUNTADMIN;
USE WAREHOUSE CROSSLAB_FINANCE_G01_WH;
CREATE SEMANTIC VIEW CROSSLAB_FINANCE_G01.KIT.NATIVE_STAR
TABLES (
  f AS CROSSLAB_FINANCE_G01.KIT.DemoOperatingSpend PRIMARY KEY (MonthStart, LocationId, SpendCategory, CurrencyCode),
  d1 AS CROSSLAB_FINANCE_G01.KIT.DimSpendMonth PRIMARY KEY (MonthStart),
  d2 AS CROSSLAB_FINANCE_G01.KIT.DimSpendLocation PRIMARY KEY (LocationId),
  d3 AS CROSSLAB_FINANCE_G01.KIT.DimSpendCategory PRIMARY KEY (SpendCategory),
  d4 AS CROSSLAB_FINANCE_G01.KIT.DimSpendCurrency PRIMARY KEY (CurrencyCode)
)
RELATIONSHIPS (
  f (MonthStart) REFERENCES d1 (MonthStart),
  f (LocationId) REFERENCES d2 (LocationId),
  f (SpendCategory) REFERENCES d3 (SpendCategory),
  f (CurrencyCode) REFERENCES d4 (CurrencyCode)
)
DIMENSIONS (
  d1.x_MonthStart AS d1.MonthStart,
  d1.x_YearMonth AS d1.YearMonth,
  d1.x_CalendarYear AS d1.CalendarYear,
  d1.x_CalendarQuarter AS d1.CalendarQuarter,
  d1.x_MonthNumber AS d1.MonthNumber,
  d2.x_LocationId AS d2.LocationId,
  d2.x_LocationName AS d2.LocationName,
  d3.x_SpendCategory AS d3.SpendCategory,
  d4.x_CurrencyCode AS d4.CurrencyCode,
  d4.x_CurrencyName AS d4.CurrencyName
)
METRICS (
  f.budget AS SUM(BudgetAmount),
  f.actual AS SUM(ActualAmount),
  f.overspend AS SUM(ActualAmount - BudgetAmount),
  f.variance_pct AS 100 * SUM(ActualAmount - BudgetAmount) / NULLIF(SUM(BudgetAmount), 0)
)
COMMENT = 'Native synthetic CrossLab reference; not live Fabric data'
AI_SQL_GENERATION 'Filter currency to USD and use the exact month range. Positive actual minus budget means overspend.';
