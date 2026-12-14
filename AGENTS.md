# Instructions pour Cortex Code - installation des prerequis Snowflake (lab Finance)

Ce depot installe les prerequis **cote Snowflake** du lab CrossLab Finance
(Microsoft Fabric x Snowflake) : kit synthetique `CROSSLAB_FINANCE_G01.KIT`.
Source : kit `CrossLab-Finance-Snowflake.zip` du depot Fabric-Snowflake.

## Parametres (a confirmer avec l'utilisateur avant toute execution)

| Parametre | Valeur |
|---|---|
| Role d'installation | `ACCOUNTADMIN` pour toutes les etapes (proprietaire de tous les objets) |
| Warehouse dedie | `CROSSLAB_FINANCE_G01_WH` (XSMALL, auto-suspend 60 s, cree par 00) |
| Base / schema | `CROSSLAB_FINANCE_G01` / `KIT` |
| Semantic view / agent | `NATIVE_STAR` / `NATIVE_CORTEX` (affiche « CrossLab Finance ») |
| Role de lecture du lab | `CROSSLAB_FINANCE_G01_READER` (cree par 13) |
| Utilisateurs du lab | a demander : recoivent `CROSSLAB_FINANCE_G01_READER` |

## Etapes - executer dans l'ordre, s'arreter a la premiere erreur

1. Verifier le contexte : `SELECT CURRENT_ACCOUNT(), CURRENT_ROLE();` et que la base
   `CROSSLAB_FINANCE_G01` et le warehouse `CROSSLAB_FINANCE_G01_WH` n'existent pas deja.
   S'ils existent : STOP, demander.
2. Executer `sql/00_create_warehouse.sql`, et verifier que le warehouse est cree **avant** l'etape 3.
3. Executer `sql/01_setup.sql` (base, schema, format CSV, stage `KIT_FILES`, 5 tables).
4. Televerser les 5 CSV de `data/` a la racine du stage, sans compression :
   `snow stage copy data/ @CROSSLAB_FINANCE_G01.KIT.KIT_FILES --no-auto-compress`
   (ou `python3 prepare_upload.py`, qui genere les `PUT` avec controle des empreintes).
5. Executer `sql/02_load.sql` (COPY INTO, `FORCE = FALSE`).
6. Executer `sql/03_validate_native.sql` et comparer aux resultats attendus.
7. Executer `sql/04_semantic_view.sql` (semantic view `NATIVE_STAR`).
8. Executer `sql/05_cortex.sql` (agent `NATIVE_CORTEX`, 5 questions d'onboarding).
9. Executer `sql/06_validate_cortex.sql` (oracle via la semantic view).
10. Executer `sql/13_create_lab_role.sql` : role `CROSSLAB_FINANCE_G01_READER` et ses 12 grants
    (l'USAGE sur le serveur MCP est pose dans le notebook) ; puis
    `GRANT ROLE CROSSLAB_FINANCE_G01_READER TO USER <user>` pour chaque utilisateur indique.
11. Recette avec le role du lab :
    `snow sql --role CROSSLAB_FINANCE_G01_READER --warehouse CROSSLAB_FINANCE_G01_WH -f sql/14_test_installation.sql`
    Attendu : 7 lignes `STATUS = PASS` (A1-A4 SQL, B1-B3 appels reels a l'agent).
    La partie B consomme des credits Cortex : la lancer avec l'accord de l'utilisateur.
12. Optionnel, avec accord : `sql/15_add_to_cowork.sql` rattache l'agent a l'objet CoWork
    (`SHOW SNOWFLAKE INTELLIGENCES;` pour son nom) afin qu'il apparaisse dans CoWork.
13. Uniquement si l'agent a ete cree sans les questions d'onboarding :
    `sql/16_add_sample_questions.sql` reapplique la spec complete.

## Resultats attendus

| Table | Lignes |
|---|---:|
| DemoOperatingSpend | 864 |
| DimSpendMonth | 24 |
| DimSpendLocation | 6 |
| DimSpendCategory | 6 |
| DimSpendCurrency | 1 |

Question de reference (Q3 2026, USD) : location **LO04**, depassement **40 369,14** ;
categorie a revoir **Energy & Utilities**, ecart **26 048,51**.

## Tests de recette (`sql/14_test_installation.sql`)

| Test | Verifie |
|---|---|
| A1 | Comptages des 5 tables lus par le role du lab |
| A2 / A3 | Semantic view : LO04 / 40 369,14 et Energy & Utilities / 26 048,51 |
| A4 | Agent visible par le role du lab |
| B1 | Agent : outil `NativeAnalyst`, repond LO04 + Energy & Utilities |
| B2 | Agent : totaux Q3 2026 (ecart ~120 052 USD) |
| B3 | Agent : refuse de presenter le snapshot comme des donnees live Fabric |

## Fin du setup

Le setup des prerequis s'arrete ici. **Ne pas executer** les notebooks de `notebook/`
pendant le setup : ils se deroulent pas a pas pendant le hands-on avec les equipes Microsoft
(agent natif, lecture OneLake / Iceberg, serveur MCP + OAuth Foundry, self-service Fabric).

## Regles

- Installation en `ACCOUNTADMIN` uniquement. Les connexions du lab (Foundry/OAuth,
  participants, tests de l'agent) utilisent `CROSSLAB_FINANCE_G01_READER`, jamais `ACCOUNTADMIN`
  (bloque par defaut par Snowflake OAuth).
- Aucun `CREATE OR REPLACE`, `DROP`, `GRANT` hors script 13 ni changement de parametre de compte
  (notamment `CORTEX_ENABLED_CROSS_REGION`) sans accord explicite.
- Ne pas relancer les creations pour corriger un probleme de droits.
- `optional/12_fabric_mcp_connector.sql.template` (Snowflake -> MCP du Data Agent Fabric) est une
  experimentation admin, desactivee et non validee : ne pas l'executer sans demande explicite.
- Les donnees sont un snapshot synthetique : jamais des donnees Finance reelles.
