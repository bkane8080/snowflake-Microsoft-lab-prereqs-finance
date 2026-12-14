# Prerequis Snowflake - Lab CrossLab Finance (Microsoft Fabric x Snowflake)

Installe dans Snowflake le snapshot synthetique Finance (depenses operationnelles,
budget vs reel), la semantic view `NATIVE_STAR`, l'agent Cortex `NATIVE_CORTEX`
(« CrossLab Finance »), le warehouse `CROSSLAB_FINANCE_G01_WH` et le role de lecture
`CROSSLAB_FINANCE_G01_READER`.

La suite du lab (agent natif, lecture OneLake / Iceberg, serveur MCP + OAuth pour Foundry,
self-service Fabric / SharePoint) se deroule pendant le hands-on dans les notebooks guides
de `notebook/`, qui ne sont **pas** executes pendant le setup.

## Installation avec Cortex Code

```bash
git clone https://github.com/bkane8080/snowflake-Microsoft-lab-prereqs-finance.git
cd snowflake-Microsoft-lab-prereqs-finance
```

Ouvrir le dossier dans Cortex Code, puis demander :

> Installe les prerequis Snowflake du lab en suivant AGENTS.md.

Cortex Code confirme le role et le warehouse, puis execute les etapes
00 → 01 → upload CSV → 02 → 03 → 04 → 05 → 06 → 13 → 14 (→ 15 optionnel : affichage dans CoWork).

Question du lab : *Which location overspent most in Q3 2026, and which category should Finance review first?*
Reponse de reference : LO04 (40 369,14 USD), Energy & Utilities (26 048,51 USD).

## Contenu

- `sql/00` a `sql/06` : scripts du kit (warehouse, setup, chargement, validations, semantic view, agent).
- `sql/13` a `sql/16` : role de lecture, recette PASS/FAIL, affichage CoWork, questions d'onboarding.
- `data/` : 5 CSV synthetiques ; `manifest.json` : empreintes, attendus et identifiants Fabric.
- `templates/` : SQL OneLake / Iceberg du kit (repris pas a pas dans le notebook).
- `optional/12_fabric_mcp_connector.sql.template` : connecteur Snowflake -> MCP Fabric, non valide.
- `notebook/CROSSLAB_FINANCE_HANDS_ON.ipynb` : hands-on guide, etapes numerotees.
- `notebook/CROSSLAB_FINANCE_HANDS_ON_EN.ipynb` : meme hands-on en anglais (SQL identique).
- `AGENTS.md` : procedure detaillee suivie par Cortex Code.
- `fiche-atelier.md`, `participant.md`, `preparation-snowflake.md`, `docs/` : guides du kit.
