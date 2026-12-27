# E-commerce Data Engineering on Google Cloud

A practical end-to-end portfolio project that generates linked synthetic marketplace data in **four existing SQL Server databases**, extracts it with **Apache Airflow 3.4 running in Docker**, stores raw Parquet in **GCS Bronze**, transforms it with **PySpark + Delta Lake on Dataproc** into **GCS Silver**, exposes Silver through **BigLake Delta external tables**, loads **38 native BigQuery Gold tables**, and serves analytics in **Metabase**.

> **Important scope:** this repository keeps the four existing databases and their 40 business tables. It does not create a fifth source database. Airflow currently handles SQL Server → GCS Bronze. The supplied Silver notebooks are run interactively in Dataproc JupyterLab. BigQuery Gold SQL is run in BigQuery Studio. These downstream steps are not yet orchestrated by Airflow.

## Start here

1. Read [the beginner start-here guide](docs/00-START-HERE.md).
2. Follow the [complete implementation order](docs/01-END-TO-END-RUNBOOK.md).
3. Use the stage guides below. Complete and validate each stage before moving on.

## Architecture

![End-to-end architecture](docs/architecture.png)

[Architecture explanation](docs/architecture.md) · [Business overview](docs/README_Ecommerce_Project_Business_Overview.md)

## Repository map

| Folder | Contents |
|---|---|
| `data-generation/` | Original Python generator, four SQL schemas, Parquet bulk loader, business validation |
| `airflow-etl/` | Airflow 3.4 Docker setup, four SQL Server domain DAGs, shared Bronze extraction code, metadata SQL |
| `dataproc-silver/` | Four full PySpark notebooks covering all 40 source tables, Delta MERGE, quarantine and watermark logic |
| `bigquery-gold/` | 40 BigLake external-table definitions, 38 Gold table definitions and initial/incremental MERGE SQL |
| `metabase/` | Metabase Docker setup, BigQuery connection guide, dashboard build instructions and sample SQL |
| `docs/` | Beginner runbook, GCP Console + Cloud Shell guides, IAM matrix, screenshots and troubleshooting |
| `tests/` | Repository and data-validation guidance |

## Four source databases / 40 business tables

| Source database | Business tables | Count |
|---|---|---:|
| `ecommerce_oms_db` | Marketplaces, sellers, customers, products, listings, orders, items, status history, returns | 11 |
| `ecommerce_payment_db` | Payment transactions, attempts, COD, fund accounts, bank statements, refunds, commissions, settlements, payouts | 14 |
| `ecommerce_warehouse_db` | Warehouses, inventory, movements, warehouse orders, picking/packing, shipments, tracking events | 7 |
| `ecommerce_logistics_db` | Logistics partners, service areas, shipments, delivery attempts, COD, reverse logistics, invoices | 8 |
| **Total** | | **40** |

The authoritative table inventory is in [data-generation/README.md](data-generation/README.md).

## Implementation status (read before running)

| Stage | What is in the repository | Validation status |
|---|---|---|
| Data generation | Original generator and schemas retained; password default removed | Python syntax/static review only; live SQL Server run required |
| Airflow → Bronze | Four domain DAGs, common extraction module, metadata SQL and Docker Compose | Compose/DAG static review; live Windows-to-Docker and GCP test required |
| Bronze → Silver | Four canonical notebooks, all 40 tables, Delta MERGE/quarantine/watermarks | Notebook syntax review only; Dataproc execution required |
| Silver → BigLake | SQL for 40 Delta external tables | Must run after `_delta_log` exists for all tables |
| BigLake → Gold | SQL for 38 native tables and idempotent MERGEs | Must run and validate in the target BigQuery project |
| Metabase | Docker Compose and BigQuery connection/dashboard instructions | Must connect to the user's BigQuery project and build/save dashboards |

A script or notebook being present does **not** mean it has been executed successfully in your cloud account.

## Stage guides

- [00 — Start here](docs/00-START-HERE.md)
- [01 — End-to-end runbook](docs/01-END-TO-END-RUNBOOK.md)
- [02 — SQL Server and data generation](data-generation/README.md)
- [03 — Airflow + Docker + SQL Server](airflow-etl/README.md)
- [04 — GCP project, billing, APIs and IAM](docs/03-GCP-PROJECT-IAM.md)
- [05 — GCS Bronze and Airflow credentials](docs/04-GCS-BRONZE.md)
- [06 — Dataproc + JupyterLab + Silver](dataproc-silver/README.md)
- [07 — BigQuery BigLake + Gold](bigquery-gold/README.md)
- [08 — Metabase + BigQuery](metabase/README.md)
- [09 — Ubuntu VM deployment](docs/09-UBUNTU-VM.md)
- [Troubleshooting](docs/troubleshooting.md)
- [IAM and service-account matrix](docs/05-IAM-SERVICE-ACCOUNTS.md)
- [Repository validation report](docs/REPOSITORY_VALIDATION.md)

## Placeholders you must replace

Search the repository for `YOUR_PROJECT_ID`, `YOUR_PROJECT_NUMBER`, and `YOUR_GCS_BUCKET`. Replace them with your own GCP project ID, project number, and globally unique bucket name before running GCP SQL or commands. The repository intentionally does not publish your account-specific project identifiers.

## Security

Never commit `.env`, passwords, downloaded service-account JSON keys, ADC files, private keys, database backups, generated Parquet/CSV files, or Airflow logs. Use the provided `.env.example` files and keep credentials outside the Git working tree. Rotate any password that appeared in an older copy of the repository.
