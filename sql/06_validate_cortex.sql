USE ROLE ACCOUNTADMIN;
USE WAREHOUSE CROSSLAB_FINANCE_G01_WH;
SHOW SEMANTIC VIEWS IN SCHEMA CROSSLAB_FINANCE_G01.KIT;
DESCRIBE AGENT CROSSLAB_FINANCE_G01.KIT.NATIVE_CORTEX;
-- First rank locations over Q3 2026 in USD; expected top location LO04, overspend 40369.14.
SELECT * FROM SEMANTIC_VIEW(
    CROSSLAB_FINANCE_G01.KIT.NATIVE_STAR
    METRICS f.overspend
    DIMENSIONS d2.x_LocationId
    WHERE d1.x_MonthStart >= DATE '2026-07-01'
        AND d1.x_MonthStart < DATE '2026-10-01'
        AND d4.x_CurrencyCode = 'USD'
)
ORDER BY overspend DESC
LIMIT 3;
-- At the winning location, expected leading category Energy & Utilities, overspend 26048.51.
SELECT * FROM SEMANTIC_VIEW(
    CROSSLAB_FINANCE_G01.KIT.NATIVE_STAR
    METRICS f.overspend
    DIMENSIONS d3.x_SpendCategory
    WHERE d1.x_MonthStart >= DATE '2026-07-01'
        AND d1.x_MonthStart < DATE '2026-10-01'
        AND d2.x_LocationId = 'LO04'
        AND d4.x_CurrencyCode = 'USD'
)
ORDER BY overspend DESC
LIMIT 3;
-- Then use the Snowsight agent playground under the participant role and compare to 03_validate_native.sql.
