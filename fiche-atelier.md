# Fiche atelier — Finance

- Workspace Fabric de référence : [wks_finance_group_01](https://app.powerbi.com/groups/f6277b8e-f922-4e27-8352-65665b1657a9/list?ctid=51336baf-4969-42f8-9001-867d642703c5)
- [Lakehouse](https://app.powerbi.com/groups/f6277b8e-f922-4e27-8352-65665b1657a9/lakehouses/edf316ca-f693-4220-b504-4dfe7a2a02a3?ctid=51336baf-4969-42f8-9001-867d642703c5) · [Modèle Power BI](https://app.powerbi.com/groups/f6277b8e-f922-4e27-8352-65665b1657a9/datasets/ea364946-aa46-4cb8-9356-ca3ea37c4961?ctid=51336baf-4969-42f8-9001-867d642703c5) · [Rapport Power BI](https://app.powerbi.com/groups/f6277b8e-f922-4e27-8352-65665b1657a9/reports/9c11fa1f-a2d5-4fd8-83ad-cc7dbfe1fb7c?ctid=51336baf-4969-42f8-9001-867d642703c5) · [Data Agent publié](https://app.powerbi.com/groups/f6277b8e-f922-4e27-8352-65665b1657a9/aiskills/3c78bc17-6252-4acf-9848-780b7980d050?ctid=51336baf-4969-42f8-9001-867d642703c5)
- Snowflake : base `CROSSLAB_FINANCE_G01`, schéma `KIT`, warehouse `CROSSLAB_FINANCE_G01_WH`. Compte, rôles et connexion CLI à confirmer par l’organisateur.
- Source Fabric : `dbo.DemoOperatingSpend`. Le [manifeste](manifest.json) donne l’endpoint MCP du Data Agent et le chemin MCP Snowflake optionnel.
- Question : Which location overspent most in Q3 2026, and which category should Finance review first?

| Table | Lignes attendues |
| --- | ---: |
| `DemoOperatingSpend` | 864 |
| `DimSpendMonth` | 24 |
| `DimSpendLocation` | 6 |
| `DimSpendCategory` | 6 |
| `DimSpendCurrency` | 1 |

## Résultat de référence

- location: LO04
- category: Energy & Utilities
- overspend: 40369.14
- category_gap: 26048.51

## État de la recette

Préparation SQL, Cortex, OneLake et connecteurs Snowflake : à valider dans le compte cible.
