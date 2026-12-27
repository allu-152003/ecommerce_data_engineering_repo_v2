# 01 — End-to-end implementation runbook

Use this as the master checklist. Detailed UI and Cloud Shell instructions are linked at each stage.

| Order | Stage | Main action | Evidence required before continuing |
|---:|---|---|---|
| 1 | Source database | Create/verify four SQL Server databases and 40 business tables | SQL Server queries return the expected databases/tables |
| 2 | Data generation | Run a 1 GB initial pilot | Generator run is `COMPLETED`; table audit and row counts are sensible |
| 3 | Source validation | Run business validation | No unexpected relationship/financial issues; intentional injected exceptions are understood |
| 4 | Airflow Docker | Build image and start Airflow 3.4 services | `docker compose ps` shows services healthy; UI opens on `http://localhost:8080` |
| 5 | SQL Server connectivity | Create four Airflow SQL connections | Each connection test passes; container can reach SQL Server TCP port |
| 6 | ETL metadata | Run metadata setup + seed scripts in each source database | `etl_table_watermarks`, `etl_table_audit`, `etl_pipeline_runs` exist and business tables are seeded |
| 7 | GCP identity | Create Airflow Bronze writer service account and configure local ADC impersonation | Airflow worker can authenticate as the intended service account |
| 8 | Bronze | Trigger OMS DAG first | Parquet objects appear under `bronze/oms_db/`; audit/watermark rows advance only after upload verification |
| 9 | Remaining Bronze | Trigger Payment, Warehouse, Logistics DAGs | All 40 source tables have Bronze objects or an explained empty-table case |
| 10 | Dataproc | Create a small cluster with Jupyter + Delta; open JupyterLab | PySpark kernel sees Spark and Delta; test read of one Bronze table succeeds |
| 11 | Silver | Run the four canonical notebooks | 40 Delta directories contain `_delta_log`; quarantine and watermark metrics reviewed |
| 12 | BigLake | Create `ecommerce_external` dataset and BigQuery Cloud Resource connection | Connection service account can read Silver; first Delta external table query succeeds |
| 13 | Gold DDL | Create `ecommerce_gold` dataset and run Gold table DDL | Expected 38 native base tables exist |
| 14 | Gold MERGE | Run the multi-statement initial/incremental MERGE SQL | Script completes; row counts and business reconciliation checks reviewed |
| 15 | Metabase | Run Metabase with persistent PostgreSQL app DB and connect BigQuery | Metabase connection test succeeds and Gold tables appear |
| 16 | Dashboards | Build and save business questions/cards and dashboards | Dashboard contains tested KPIs with appropriate filters and currency formatting |
| 17 | Operations | Configure alerts, backup and cost controls; stop/delete idle Dataproc clusters | No unused billable resources remain |

## Architecture boundaries

- Airflow currently handles SQL Server → GCS Bronze only.
- Dataproc notebooks are manually launched in JupyterLab in this version.
- BigQuery SQL scripts are run manually in BigQuery Studio.
- Metabase queries native Gold tables; it should not need write access to BigQuery.

Automating Dataproc and BigQuery from Airflow can be a later enhancement after the manual stages are validated.
