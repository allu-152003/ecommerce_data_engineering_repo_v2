# 00 — Start here (beginner guide)

This is a learning project. You do not need to know every technology before starting. Follow the stages in order; each stage explains what the service does, where to click in the UI, which command to run, and what result to verify.

## What you are building

- **SQL Server:** operational source system with four databases.
- **Python data generator:** creates linked synthetic marketplace transactions.
- **Docker:** runs a repeatable local container environment.
- **Apache Airflow:** schedules and monitors SQL Server extraction into GCS.
- **Google Cloud Storage (GCS):** stores raw Bronze Parquet and cleaned Silver Delta tables.
- **Dataproc:** managed Spark cluster that runs PySpark notebooks.
- **Delta Lake:** table format with transaction logs and MERGE/upsert support.
- **BigLake / BigQuery:** exposes Silver Delta and builds native Gold tables.
- **Metabase:** BI tool for KPI cards, charts and dashboards.

## Before you start

1. A Windows PC with enough disk for SQL Server data files and temporary batches.
2. SQL Server Developer Edition, SSMS, ODBC Driver 18, Python and Docker Desktop.
3. A Google account and a GCP project with billing enabled.
4. A payment method may be required by Google Cloud. Set a budget alert before creating billable services. A budget alert is not a hard spending cap.
5. A GitHub account for publishing the cleaned repository.

## Learn the pipeline vocabulary

| Term | Meaning in this project |
|---|---|
| Initial load | First extraction of the existing source data |
| Incremental load | Later extraction of records after a stored watermark |
| Watermark | Timestamp column/value used to track extraction progress |
| Bronze | Raw Parquet files landed in GCS |
| Silver | Cleaned and validated Delta tables in GCS |
| BigLake external table | BigQuery object that reads a Delta table in GCS through a connection |
| Gold | Native BigQuery fact/dimension tables for reporting |
| Service account | Non-human identity used by a workload or service |
| IAM role | Set of permissions granted to a user or service account |

## Recommended order

1. [Generate a 1 GB SQL Server pilot](../data-generation/README.md).
2. [Start Airflow in Docker and connect the four SQL Server databases](../airflow-etl/README.md).
3. [Create the GCP project resources and service accounts](03-GCP-PROJECT-IAM.md).
4. [Configure the Bronze bucket and Airflow's GCP connection](04-GCS-BRONZE.md).
5. [Create a Dataproc cluster, open JupyterLab and run the four Silver notebooks](../dataproc-silver/README.md).
6. [Create 40 BigLake external tables and 38 Gold tables](../bigquery-gold/README.md).
7. [Connect Metabase to BigQuery and create dashboards](../metabase/README.md).

Do not proceed to the next stage until the current stage's verification checklist passes.
