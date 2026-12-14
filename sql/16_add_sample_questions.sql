-- Re-applies the full agent specification (with onboarding questions) to an agent
-- created by an older 05. MODIFY LIVE VERSION replaces the WHOLE specification:
-- keep this spec identical to sql/05_cortex.sql.
USE ROLE ACCOUNTADMIN;
ALTER AGENT CROSSLAB_FINANCE_G01.KIT.NATIVE_CORTEX SET PROFILE = '{"display_name":"CrossLab Finance"}';
ALTER AGENT CROSSLAB_FINANCE_G01.KIT.NATIVE_CORTEX
  MODIFY LIVE VERSION SET SPECIFICATION =
$$
models:
  orchestration: auto
orchestration:
  tool_not_accessible: reject
  budget:
    seconds: 60
    tokens: 8000
instructions:
  orchestration: "Use NativeAnalyst for all workshop numbers. Filter currency to USD and use the exact month range. Positive actual minus budget means overspend."
  response: "Report period, units and sources. Explain these are synthetic snapshots. Do not claim live access."
  sample_questions:
    - question: "Which location overspent most in Q3 2026, and which category should Finance review first?"
    - question: "What were total budget, actual and variance % in USD for Q3 2026?"
    - question: "Show the monthly overspend of location LO04 in 2026."
    - question: "Which spend categories were over budget across all locations in Q3 2026?"
    - question: "Is this live Fabric data? Can you confirm this month's actuals?"
tools:
  - tool_spec:
      name: NativeAnalyst
      type: cortex_analyst_text_to_sql
      description: "Query the native synthetic Finance star."
tool_resources:
  NativeAnalyst:
    semantic_view: "CROSSLAB_FINANCE_G01.KIT.NATIVE_STAR"
    execution_environment:
      type: warehouse
      warehouse: "CROSSLAB_FINANCE_G01_WH"
      query_timeout: 60
$$;

DESCRIBE AGENT CROSSLAB_FINANCE_G01.KIT.NATIVE_CORTEX;
