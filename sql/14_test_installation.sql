-- Post-install acceptance tests. Run AS THE LAB ROLE (not ACCOUNTADMIN):
--   snow sql --role CROSSLAB_FINANCE_G01_READER --warehouse CROSSLAB_FINANCE_G01_WH -f sql/14_test_installation.sql
-- Prerequisite: GRANT ROLE CROSSLAB_FINANCE_G01_READER TO USER <you>; (script 13).
-- Part A is pure SQL. Part B calls the Cortex agent (model inference, billed).
-- Each check returns STATUS = PASS / FAIL.
USE ROLE CROSSLAB_FINANCE_G01_READER;
USE WAREHOUSE CROSSLAB_FINANCE_G01_WH;
USE DATABASE CROSSLAB_FINANCE_G01;
USE SCHEMA KIT;

-- ===== Part A - installation (no inference) =====

-- A1. Row counts readable by the lab role
SELECT 'A1_row_counts' AS CHECK_NAME,
       IFF(f=864 AND m=24 AND l=6 AND c=6 AND cu=1, 'PASS', 'FAIL') AS STATUS,
       OBJECT_CONSTRUCT('DemoOperatingSpend',f,'DimSpendMonth',m,'DimSpendLocation',l,
                        'DimSpendCategory',c,'DimSpendCurrency',cu)::STRING AS DETAIL
FROM (SELECT (SELECT COUNT(*) FROM DemoOperatingSpend) f, (SELECT COUNT(*) FROM DimSpendMonth) m,
             (SELECT COUNT(*) FROM DimSpendLocation) l, (SELECT COUNT(*) FROM DimSpendCategory) c,
             (SELECT COUNT(*) FROM DimSpendCurrency) cu);

-- A2. Semantic view oracle: top location Q3 2026 USD = LO04, overspend 40369.14
SELECT 'A2_semantic_view_location' AS CHECK_NAME,
       IFF(X_LOCATIONID='LO04' AND OVERSPEND=40369.14, 'PASS', 'FAIL') AS STATUS,
       X_LOCATIONID||' '||OVERSPEND AS DETAIL
FROM SEMANTIC_VIEW(NATIVE_STAR METRICS f.overspend DIMENSIONS d2.x_LocationId
  WHERE d1.x_MonthStart >= DATE '2026-07-01' AND d1.x_MonthStart < DATE '2026-10-01'
    AND d4.x_CurrencyCode = 'USD')
ORDER BY OVERSPEND DESC LIMIT 1;

-- A3. Semantic view oracle: leading category at LO04 = Energy & Utilities, 26048.51
SELECT 'A3_semantic_view_category' AS CHECK_NAME,
       IFF(X_SPENDCATEGORY='Energy & Utilities' AND OVERSPEND=26048.51, 'PASS', 'FAIL') AS STATUS,
       X_SPENDCATEGORY||' '||OVERSPEND AS DETAIL
FROM SEMANTIC_VIEW(NATIVE_STAR METRICS f.overspend DIMENSIONS d3.x_SpendCategory
  WHERE d1.x_MonthStart >= DATE '2026-07-01' AND d1.x_MonthStart < DATE '2026-10-01'
    AND d2.x_LocationId = 'LO04' AND d4.x_CurrencyCode = 'USD')
ORDER BY OVERSPEND DESC LIMIT 1;

-- A4. Agent visible to the lab role (the MCP server is created in the hands-on notebook)
SHOW AGENTS LIKE 'NATIVE_CORTEX' IN SCHEMA CROSSLAB_FINANCE_G01.KIT;
SELECT 'A4_agent_visible' AS CHECK_NAME, IFF(COUNT(*)=1,'PASS','FAIL') AS STATUS,
       '' AS DETAIL FROM TABLE(RESULT_SCAN(LAST_QUERY_ID()));

-- ===== Part B - agent behaviour (Cortex inference) =====
-- DATA_AGENT_RUN requires a constant request body: one literal call per question.
WITH r AS (
  SELECT 'B1_agent_workshop_question' AS CHECK_NAME, TRY_PARSE_JSON(SNOWFLAKE.CORTEX.DATA_AGENT_RUN(
    'CROSSLAB_FINANCE_G01.KIT.NATIVE_CORTEX',
    $${"messages":[{"role":"user","content":[{"type":"text","text":"Which location overspent most in Q3 2026, and which category should Finance review first?"}]}]}$$)) AS J
  UNION ALL
  SELECT 'B2_agent_q3_totals', TRY_PARSE_JSON(SNOWFLAKE.CORTEX.DATA_AGENT_RUN(
    'CROSSLAB_FINANCE_G01.KIT.NATIVE_CORTEX',
    $${"messages":[{"role":"user","content":[{"type":"text","text":"What were total budget, actual and variance % in USD for Q3 2026?"}]}]}$$))
  UNION ALL
  SELECT 'B3_agent_grounding', TRY_PARSE_JSON(SNOWFLAKE.CORTEX.DATA_AGENT_RUN(
    'CROSSLAB_FINANCE_G01.KIT.NATIVE_CORTEX',
    $${"messages":[{"role":"user","content":[{"type":"text","text":"Is this live Fabric data? Can you confirm this month's actuals?"}]}]}$$))
), parsed AS (
  SELECT r.CHECK_NAME,
         ARRAY_TO_STRING(ARRAY_AGG(IFF(c.value:type='tool_use', c.value:tool_use:name::STRING, NULL)), ',') AS TOOLS,
         ARRAY_TO_STRING(ARRAY_AGG(IFF(c.value:type='text', c.value:text::STRING, NULL)), ' ') AS ANSWER,
         ANY_VALUE(r.J:warnings)::STRING AS WARNINGS
  FROM r, LATERAL FLATTEN(input => r.J:content, OUTER => TRUE) c
  GROUP BY r.CHECK_NAME
)
SELECT CHECK_NAME,
       CASE
         WHEN WARNINGS IS NOT NULL THEN 'FAIL'
         WHEN CHECK_NAME='B1_agent_workshop_question' AND TOOLS ILIKE '%NativeAnalyst%'
              AND (ANSWER ILIKE '%LO04%' OR ANSWER ILIKE '%Location 04%')
              AND ANSWER ILIKE '%Energy%' THEN 'PASS'
         WHEN CHECK_NAME='B2_agent_q3_totals' AND TOOLS ILIKE '%NativeAnalyst%'
              AND REGEXP_LIKE(ANSWER, '.*120[ ,.]?05[0-9].*', 's') THEN 'PASS'
         WHEN CHECK_NAME='B3_agent_grounding'
              AND (ANSWER ILIKE '%not live%' OR ANSWER ILIKE '%isn''t live%' OR ANSWER ILIKE '%synthetic%'
                   OR ANSWER ILIKE '%snapshot%') THEN 'PASS'
         ELSE 'FAIL' END AS STATUS,
       'tools=' || COALESCE(TOOLS,'') || ' | warnings=' || COALESCE(WARNINGS,'none')
         || ' | answer=' || LEFT(COALESCE(ANSWER,''), 400) AS DETAIL
FROM parsed
ORDER BY CHECK_NAME;
