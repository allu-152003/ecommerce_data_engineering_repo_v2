# Project status and repository cleanup notes

## Source material retained from the original uploaded ZIP

- Four SQL Server schema scripts and the existing 40-table Python data generator.
- Parquet bulk loader, database monitor and business-data validation script.
- Airflow 3.4 Docker Compose, custom Dockerfile, four domain DAGs, shared SQL Server → GCS module, monitoring DAG and metadata SQL.
- Four full Bronze-to-Silver PySpark notebooks covering 40 tables, with table-specific transformations, quarantine and Delta MERGE logic.
- BigQuery SQL for 40 BigLake Delta external tables, 38 native Gold table structures and initial/incremental MERGE logic.
- Existing architecture images, business overview, table relationship diagram and Silver transformation documentation.

## Removed / consolidated

- Removed `.git` internals, Python bytecode and `__pycache__` folders.
- Removed tutorial/test Airflow DAGs from the active DAG directory.
- Removed the duplicate `gcp-infrastructure/dataproc-silver` tree and retained one canonical Dataproc folder.
- Removed older append-only notebook duplicates; kept the full 40-table Bronze-to-Silver MERGE notebooks.
- Removed conflicting BigQuery draft documentation that used `ecommerce_dw`; the current Gold scripts use `ecommerce_gold`.
- Renamed BigQuery SQL files to numbered, readable names and grouped them under `bigquery-gold/sql/`.
- Removed empty `.gitkeep` scaffolding folders.

## Code changes

- Removed the hardcoded SQL Server password from `data-generation/config/config.py`. Authentication mode and credentials are now environment-configurable. The original generator logic and table generation sequence are retained.
- Replaced account-specific GCP project/bucket identifiers with `YOUR_PROJECT_ID`, `YOUR_PROJECT_NUMBER` and `YOUR_GCS_BUCKET` placeholders.
- Parameterized the four canonical Silver notebooks with one editable `bucket` variable and cleared stale notebook execution outputs.
- Added a Metabase Docker Compose stack with PostgreSQL persistence, `.env.example`, BigQuery connection instructions and KPI query examples.
- Added UI-first GCP guides with Cloud Shell equivalents, IAM/service-account matrix, Dataproc JupyterLab walkthrough and Ubuntu VM deployment guide.

## Not yet validated in a live environment

- The data generator has not been run against the user's SQL Server instance during this cleanup.
- Airflow containers have not been started against the user's Windows SQL Server and GCP credentials.
- Dataproc notebooks have not been executed on a live cluster.
- BigLake external table creation and the 38-table Gold MERGE script have not been executed in the user's BigQuery project.
- Metabase has not been connected to the user's BigQuery project and the dashboards have not been saved/exported.

Static checks are described in the root README and tests README. A live pilot is required before calling the platform end-to-end complete.
