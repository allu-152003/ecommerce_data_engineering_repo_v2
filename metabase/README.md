# Metabase + BigQuery dashboards

Metabase is the BI layer. It should connect to the native BigQuery Gold dataset `ecommerce_gold`, not to the raw SQL Server databases. The BigQuery data model contains 38 native Gold tables populated by the Gold MERGE script.

## 1. Run Metabase locally with Docker (Windows)

### Prerequisites

- Docker Desktop running.
- BigQuery Gold tables created and populated.
- A dedicated `metabase-bigquery` service account and JSON key created as described below.

Open PowerShell in this folder:

```powershell
Copy-Item .env.example .env
notepad .env
```

Set a long random `MB_DB_PASSWORD`. Then start the stack:

```powershell
docker compose up -d
docker compose ps
docker compose logs -f metabase
```

Open `http://localhost:3000` and finish the first-time admin setup. The Compose file uses PostgreSQL for Metabase's own application database so saved questions, dashboards, users and settings persist across container replacement. This PostgreSQL database is not your e-commerce warehouse. The published port is bound to localhost only.

Stop the stack without deleting data:

```powershell
docker compose down
```

Do not use `docker compose down --volumes` unless you intend to delete the Metabase application database and all saved dashboards/questions.

## 2. Create the Metabase BigQuery service account in GCP Console

1. Open **IAM & Admin → Service Accounts → Create service account**.
2. Name: `metabase-bigquery`.
3. Description: `Read-only access for Metabase to ecommerce Gold dataset`.
4. Create the account.
5. Grant **BigQuery Job User** (`roles/bigquery.jobUser`) at project scope.
6. Open **BigQuery Studio → Explorer → ecommerce_gold → Sharing/Permissions**. Add this service account with **BigQuery Data Viewer** (`roles/bigquery.dataViewer`) and **BigQuery Metadata Viewer** (`roles/bigquery.metadataViewer`) at dataset scope.
7. Return to **IAM & Admin → Service Accounts → metabase-bigquery → Keys**.
8. Click **Add key → Create new key → JSON**. Download the file once and store it outside the Git repository in a secure folder.

Metabase's BigQuery connector requires a service-account JSON credential. Do not reuse the Dataproc or BigLake connection identity. Do not commit the JSON key, paste it into README files, or upload it to GitHub. If the key is exposed, delete/revoke it and create a replacement.

## 3. Connect BigQuery in the Metabase UI

1. Sign in to Metabase as an administrator.
2. Click the top-right grid/settings icon.
3. Open **Admin → Databases → Add a database**.
4. Select **Google BigQuery**.
5. Display name: `E-commerce BigQuery Gold`.
6. Project ID: your actual GCP project ID (without dataset name).
7. Service account JSON file: upload the downloaded `metabase-bigquery` JSON key.
8. Datasets: choose **Only these** and enter `ecommerce_gold`. Do not include `ecommerce_external` unless you intentionally want Metabase users to query raw external Delta tables.
9. Save changes and wait for schema sync.
10. Open the database in the Data Browser and confirm the Gold tables are listed.

Official reference: [Metabase Google BigQuery connection](https://www.metabase.com/docs/latest/databases/connections/bigquery).

## 4. Test the connection with a SQL question

1. Click **New → SQL query** (or **Ask a question → Native query**, depending on the Metabase version).
2. Select `E-commerce BigQuery Gold`.
3. Run a simple query:

```sql
SELECT COUNT(*) AS total_orders
FROM `YOUR_PROJECT_ID.ecommerce_gold.fact_orders`;
```

4. Confirm a result is returned. Save it as `KPI - Total Orders`.

If the connection fails, check project ID, JSON key validity, BigQuery Job User at project scope, and Data Viewer/Metadata Viewer on the Gold dataset.

## 5. Build a KPI card in the Metabase UI

1. Open the saved question or create a new SQL question.
2. Run a query that returns exactly one row and one numeric column for a single KPI.
3. Click **Visualization** and select **Number** (sometimes shown as a single-value visualization).
4. Configure number formatting and currency/decimal settings where appropriate.
5. Click **Save** and give the question a clear name.
6. Repeat for other KPI questions.

If you do not see the Number visualization, first make sure the SQL result contains one numeric column and one row. In the query result toolbar, open the visualization picker.

## 6. Create a dashboard

1. Click **New → Dashboard**.
2. Name it `E-commerce Executive Dashboard`.
3. Click **Create**.
4. Click **Add cards** and select the saved KPI questions.
5. Arrange the KPI cards across the top.
6. Add trend questions and breakdown charts below.
7. Add dashboard filters (date, marketplace, order status) only when the underlying saved questions support those fields.
8. Click **Save**.
9. Reopen the dashboard and verify every card returns data.

Suggested dashboards:

| Dashboard | Business questions |
|---|---|
| Executive overview | Total orders, order value, average order value, cancellation rate, delivered orders |
| Payments & reconciliation | Successful payments, payment failures, refunds, COD collection gaps, UTR coverage |
| Seller settlements | Gross sales, commission, fees, deductions, refund adjustments, net payable and payouts |
| Warehouse & inventory | Inventory by warehouse, movements, pick/pack performance, stock exceptions |
| Logistics | Shipments, delivery attempts, RTO/reverse logistics, COD collections and remittances |

## 7. Sample KPI SQL

Use these only after checking the exact table/column names in `bigquery-gold/sql/01_create_gold_tables.sql`. Replace `YOUR_PROJECT_ID` before running.

### Total orders

```sql
SELECT COUNT(*) AS total_orders
FROM `YOUR_PROJECT_ID.ecommerce_gold.fact_orders`;
```

### Order value by status

```sql
SELECT order_status, COUNT(*) AS order_count, SUM(total_amount) AS order_value
FROM `YOUR_PROJECT_ID.ecommerce_gold.fact_orders`
GROUP BY order_status
ORDER BY order_count DESC;
```

### Payment status summary

```sql
SELECT transaction_status, COUNT(*) AS transaction_count, SUM(transaction_amount) AS transaction_amount
FROM `YOUR_PROJECT_ID.ecommerce_gold.fact_payment_transactions`
GROUP BY transaction_status
ORDER BY transaction_count DESC;
```

### Refund amount by status

```sql
SELECT refund_status, COUNT(*) AS refund_count, SUM(refund_amount) AS refund_total
FROM `YOUR_PROJECT_ID.ecommerce_gold.fact_refunds`
GROUP BY refund_status
ORDER BY refund_total DESC;
```

### Seller settlement totals

```sql
SELECT settlement_status, COUNT(*) AS settlement_count,
       SUM(gross_amount) AS gross_amount, SUM(net_payable) AS net_payable
FROM `YOUR_PROJECT_ID.ecommerce_gold.fact_seller_settlement_batches`
GROUP BY settlement_status
ORDER BY settlement_count DESC;
```

### Shipment status summary

```sql
SELECT shipment_status, COUNT(*) AS shipment_count
FROM `YOUR_PROJECT_ID.ecommerce_gold.fact_shipments`
GROUP BY shipment_status
ORDER BY shipment_count DESC;
```

If any field name differs in the actual DDL, use the DDL as the source of truth and correct the query before saving it.

## 8. Cost and performance settings

- Limit Metabase's synced dataset to `ecommerce_gold`.
- Avoid syncing every column/value in large external datasets.
- Prefer native Gold tables for dashboards.
- Use date filters and partitioned Gold tables where available.
- BigQuery query bytes processed are billable; test queries on small date ranges first.
- Metabase dashboard auto-refresh can repeatedly run BigQuery queries. Use a sensible refresh interval.

## 9. Troubleshooting

| Symptom | Check |
|---|---|
| `bigquery.jobs.create` denied | Project-level BigQuery Job User on Metabase SA |
| Table access denied | Data Viewer on `ecommerce_gold` |
| Tables not visible | Metadata Viewer and dataset selection in Metabase |
| Invalid credentials | Recreate/replace the dedicated JSON key; ensure correct file uploaded |
| Query works in BigQuery Console but not Metabase | Metabase is using its service-account identity, not your personal Console identity |
| No Number/KPI visualization | SQL result must return one row and a numeric field; select Number in visualization picker |
| Saved dashboards disappear after container rebuild | Confirm PostgreSQL volume is present; do not remove volumes |

## 10. Ubuntu VM deployment

For the cloud VM path, follow [Ubuntu VM deployment](../docs/09-UBUNTU-VM.md). It uses the same Compose stack, persistent PostgreSQL volume and SSH tunnel so port 3000 is not exposed publicly.
