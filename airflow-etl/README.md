# Airflow 3.4 + Docker — SQL Server to GCS Bronze

This folder contains the Airflow 3.4 Docker Compose stack and the active project DAGs. Airflow connects from Docker containers on Windows to four SQL Server databases running on the Windows host, extracts incrementally by `updated_at`, writes Snappy Parquet to GCS Bronze, and records audit/watermark state in each source database.

## Active DAGs

| DAG ID | Source database | Purpose |
|---|---|---|
| `ecommerce_oms_pipeline` | `ecommerce_oms_db` | Extract OMS tables to GCS Bronze |
| `ecommerce_payment_pipeline` | `ecommerce_payment_db` | Extract payment tables to GCS Bronze |
| `ecommerce_warehouse_pipeline` | `ecommerce_warehouse_db` | Extract warehouse tables to GCS Bronze |
| `ecommerce_logistics_pipeline` | `ecommerce_logistics_db` | Extract logistics tables to GCS Bronze |
| `ecommerce_etl_monitoring` | All four | Check recent failed pipeline/table audits every 15 minutes; email requires SMTP configuration |

`ecommerce_pipeline_common.py` contains shared extraction/upload/watermark logic. The tutorial DAGs and one-off CSV tests from the original archive were removed from the active DAG folder to keep the Airflow UI focused.

## 1. Prerequisites on Windows

1. Install SQL Server Developer Edition and SSMS.
2. Install Microsoft ODBC Driver 18 for SQL Server.
3. Install Docker Desktop and enable the WSL2 backend / Linux containers.
4. Install Google Cloud CLI.
5. Verify SQL Server Express/Developer service is running and TCP/IP is enabled.

## 2. Make SQL Server reachable from Docker

The Windows Python generator may connect with `localhost\SQLEXPRESS`. Airflow runs inside Docker and must use the Windows host gateway instead: `host.docker.internal`, TCP port `1433`. A SQL Server named instance is not a TCP port.

In **SQL Server Configuration Manager**:

1. Open **SQL Server Network Configuration → Protocols for SQLEXPRESS**.
2. Enable **TCP/IP**.
3. Open TCP/IP **Properties → IP Addresses → IPAll**.
4. Clear **TCP Dynamic Ports** and set **TCP Port** to `1433` (only if that port is free and you intend to use it).
5. Apply and restart the SQL Server (`SQLEXPRESS`) service.
6. In Windows Defender Firewall, allow inbound TCP 1433 from the local Docker/WSL network as appropriate. Avoid exposing SQL Server to public networks.

Verify in Windows PowerShell:

```powershell
Get-Service -Name 'MSSQL$SQLEXPRESS'
Test-NetConnection localhost -Port 1433
netstat -ano | findstr :1433
```

Then test from a running Airflow container:

```powershell
docker compose exec airflow-worker python -c "import socket; s=socket.create_connection(('host.docker.internal',1433),timeout=5); print('SQL Server TCP reachable'); s.close()"
```

If `ConnectionRefusedError` appears, stop here. Fix the SQL Server service/listener/firewall before configuring Airflow connections.

**Authentication:** the Windows data generator can use Windows Integrated Authentication by default. A Linux Airflow container generally cannot reuse your Windows interactive login; create a dedicated SQL Server login with read and metadata-table write permissions for the four databases, then use SQL authentication in Airflow. Store the password in Airflow's encrypted Connection record, not in a DAG or `.env` file.

## 3. Prepare Airflow environment

Open PowerShell in this folder:

```powershell
Copy-Item .env.example .env
```

Edit `.env` and set:

- `FERNET_KEY`: generate a Fernet key; do not reuse a sample.
- `AIRFLOW__API_AUTH__JWT_SECRET`: a long random secret.
- `AIRFLOW_POSTGRES_PASSWORD`: a URL-safe random password for the local Airflow metadata database.
- `_AIRFLOW_WWW_USER_USERNAME` and `_AIRFLOW_WWW_USER_PASSWORD`: the local Airflow UI administrator login.
- `GOOGLE_CLOUD_PROJECT`: your GCP project ID.
- `ECOMMERCE_GCS_BUCKET`: your bucket name.
- `APPDATA`: your Windows `%APPDATA%` directory if Docker Compose does not resolve it.

Create a Fernet key in PowerShell (requires `cryptography` installed locally):

```powershell
python -c "from cryptography.fernet import Fernet; print(Fernet.generate_key().decode())"
```

Create a JWT secret with PowerShell:

```powershell
[Convert]::ToBase64String((1..48 | ForEach-Object { Get-Random -Maximum 256 }))
```

Keep `.env` private. It is ignored by Git.

## 4. Build and start Airflow

```powershell
docker compose build
docker compose up airflow-init
docker compose up -d
docker compose ps
```

Open `http://localhost:8080`. Sign in with `_AIRFLOW_WWW_USER_USERNAME` and `_AIRFLOW_WWW_USER_PASSWORD` from your private `.env` file. The `airflow-init` service creates this account because `_AIRFLOW_WWW_USER_CREATE` is enabled in Compose.

To view logs:

```powershell
docker compose logs -f airflow-apiserver
docker compose logs -f airflow-scheduler
docker compose logs -f airflow-worker
```

To stop the local stack:

```powershell
docker compose down
```

To remove the local Airflow metadata database and volumes (destructive):

```powershell
docker compose down --volumes --remove-orphans
```

Do not use the destructive command if you want to keep Airflow users, connections and run history.

## 5. Create four SQL Server connections in Airflow UI

Open **Admin → Connections → Add connection**. Create four connections with these values (the UI label may say Microsoft SQL Server):

| Field | OMS | Payment | Warehouse | Logistics |
|---|---|---|---|---|
| Connection ID | `ecommerce_oms_sql` | `ecommerce_payment_sql` | `ecommerce_warehouse_sql` | `ecommerce_logistics_sql` |
| Connection Type | Microsoft SQL Server | Microsoft SQL Server | Microsoft SQL Server | Microsoft SQL Server |
| Host | `host.docker.internal` | same | same | same |
| Database / Schema | `ecommerce_oms_db` | `ecommerce_payment_db` | `ecommerce_warehouse_db` | `ecommerce_logistics_db` |
| Login | your SQL login | same | same | same |
| Password | your SQL password | same | same | same |
| Port | `1433` | `1433` | `1433` | `1433` |

Save each connection and test with `SELECT 1` using a connection test/diagnostic task. The Airflow provider package must be installed in the custom image for the Microsoft SQL Server connection type and `MsSqlHook` to work. If the type is missing, check the Dockerfile build logs and rebuild the image.

## 6. Set up metadata tables in all four source databases

In SSMS, select each database and run the two scripts in this order:

1. `sql/metadata_setup_template.sql`
2. `sql/metadata_seed_tables.sql`

Run them separately in each of these databases: `ecommerce_oms_db`, `ecommerce_payment_db`, `ecommerce_warehouse_db`, `ecommerce_logistics_db`. The seed script detects `DB_NAME()` and inserts the correct table list.

Verify in each database:

```sql
SELECT * FROM dbo.etl_table_watermarks ORDER BY table_name;
SELECT TOP (20) * FROM dbo.etl_table_audit ORDER BY audit_id DESC;
SELECT TOP (20) * FROM dbo.etl_pipeline_runs ORDER BY run_id DESC;
```

All 40 business tables should have the `updated_at` column added by the source schema script. If a table has no configured watermark column, the ETL will audit/fail it; fix metadata/schema before running a full load.

## 7. Configure Google Cloud connection

Follow [GCS Bronze + Airflow authentication](../docs/04-GCS-BRONZE.md). Create `google_cloud_default` using the mounted ADC file. For a local Docker run, the ADC should impersonate the dedicated `airflow-bronze-writer` service account.

## 8. Trigger the first DAG

1. Open the Airflow UI → **DAGs**.
2. Confirm the four domain DAGs and monitoring DAG are visible.
3. Unpause `ecommerce_oms_pipeline`.
4. Trigger it manually using the play/trigger control.
5. Open the DAG run → Grid/Graph → task instance logs.
6. Confirm the task succeeds.
7. Open GCS bucket → `bronze/oms_db/` and verify Parquet files exist.
8. In SSMS, check `etl_table_audit` and `etl_table_watermarks`. Watermarks should move only for successfully uploaded tables.
9. Repeat for Payment, Warehouse and Logistics only after OMS is successful.

## 9. Incremental behaviour and known limits

- The common module reads the table list from `dbo.etl_table_watermarks`.
- It extracts rows from the configured watermark window, writes Parquet chunks to GCS and checks object existence before advancing the watermark.
- A five-minute overlap is configured by default to reduce timestamp-boundary loss. It can re-read records; Silver deduplication/MERGE handles repeated keys.
- Schema fingerprint changes are audited and fail closed when schema evolution is disabled.
- Hard deletes are not captured by timestamp watermarks. Use soft-delete flags or SQL Server CDC if delete propagation is required.
- This repository does not yet trigger Dataproc or BigQuery jobs from Airflow. Those stages are manually run using the documented UIs.

## 10. Airflow screenshots

Add your screenshots to [`docs/screenshots/airflow/`](../docs/screenshots/airflow/README.md). Redact passwords, email addresses, project secrets and service-account JSON content before committing.

## Useful references

- [Apache Airflow Docker Compose](https://airflow.apache.org/docs/apache-airflow/stable/howto/docker-compose/index.html)
- [Airflow Microsoft SQL Server provider](https://airflow.apache.org/docs/apache-airflow-providers-microsoft-mssql/stable/)
- [Airflow Google provider](https://airflow.apache.org/docs/apache-airflow-providers-google/stable/)
