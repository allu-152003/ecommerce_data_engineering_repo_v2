# BigLake external staging + BigQuery Gold

The original repository contains three substantive SQL scripts. They are retained, normalized and placed in `sql/`:

1. `01_create_gold_tables.sql` — creates 38 empty native BigQuery Gold tables in `ecommerce_gold`. It does not create a dataset and does not load data.
2. `02_create_biglake_external_tables.sql` — creates 40 BigLake Delta external tables in `ecommerce_external`, one for each Silver table.
3. `03_initial_and_incremental_gold_merges.sql` — MERGEs Silver data exposed by the 40 external tables into the 38 native Gold tables. It is repeatable by business key but reads the current Silver contents on each run; it is not a source-watermark incremental query.

## 1. Pre-requisites

- All 40 Silver Delta tables exist in GCS and each has a valid `_delta_log/`.
- GCS bucket and BigQuery datasets/connection use compatible locations (the examples use `asia-south1`).
- The BigQuery Connection API is enabled.
- A BigQuery Cloud Resource connection exists and its generated service account can read the Silver bucket.
- The person running SQL needs BigQuery Job User, permission to create datasets/tables, BigQuery Connection Admin to create the connection, and BigQuery Connection User to use it. The connection service account needs Silver bucket read access.

## 2. Create datasets in BigQuery Studio (Console UI)

1. Open **BigQuery Studio** in the Google Cloud Console.
2. In Explorer, expand your project.
3. Click **Datasets → Create dataset**.
4. Create dataset ID `ecommerce_external`, choose location `asia-south1`, and create it.
5. Repeat for dataset ID `ecommerce_gold`, using the same location.
6. Confirm both datasets appear under the same project and location. Dataset location cannot be changed after creation.

Cloud Shell equivalent:

```bash
bq --location=asia-south1 mk --dataset YOUR_PROJECT_ID:ecommerce_external
bq --location=asia-south1 mk --dataset YOUR_PROJECT_ID:ecommerce_gold
```

If the datasets already exist, do not create duplicates.

## 3. Create BigQuery Cloud Resource connection (Console UI)

1. Open **BigQuery Studio → Explorer → your project → Connections**.
2. Click **Create connection**.
3. Select connection type **Cloud Resource** (current Console wording may include Agent Platform remote models, remote functions, Lakehouse and Spanner).
4. Connection ID: `ecommerce_gcs_connection`.
5. Location: `asia-south1` (same location as the dataset and bucket).
6. Click **Create connection**, then open its details.
7. Copy the generated service account ID from the connection details. Do not guess it.
8. The human creating the connection needs **BigQuery Connection Admin** (`roles/bigquery.connectionAdmin`) and **Storage Object Viewer** (`roles/storage.objectViewer`) on the bucket.
9. For Delta BigLake query access, grant the generated connection service account the roles required by Google's current Delta/Cloud Resource connection documentation: **BigQuery Viewer** (`roles/bigquery.viewer`), **BigQuery Connection User** (`roles/bigquery.connectionUser`), **Storage Viewer** (`roles/storage.viewer`), **Storage Object User** (`roles/storage.objectUser`) and **Storage Legacy Bucket Reader** (`roles/storage.legacyBucketReader`). Apply them at the project, connection and Silver bucket scopes as required by the Console's IAM role picker.
10. Save. The BigQuery connection identity is separate from the Dataproc worker and Metabase service accounts.

This BigQuery connection identity is separate from the Dataproc worker and Metabase service accounts.

### Cloud Shell equivalent

```bash
export PROJECT_ID="YOUR_PROJECT_ID"
export REGION="asia-south1"
export CONNECTION_ID="ecommerce_gcs_connection"
bq mk --connection --location="$REGION" --project_id="$PROJECT_ID" \
  --connection_type=CLOUD_RESOURCE "$CONNECTION_ID"
bq show --connection "$PROJECT_ID.$REGION.$CONNECTION_ID"
```

Copy the `serviceAccountId` from the output. The human creator also needs Storage Object Viewer on the bucket. Grant the generated connection identity the BigQuery and GCS roles listed above. For the bucket-level Storage Object User grant (replace the email with the exact generated ID):

```bash
gcloud storage buckets add-iam-policy-binding "gs://YOUR_GCS_BUCKET" \
  --member="serviceAccount:YOUR_GENERATED_CONNECTION_SERVICE_ACCOUNT" \
  --role="roles/storage.objectUser"
```

Google's current Delta BigLake guidance also lists Storage Viewer, Storage Legacy Bucket Reader, BigQuery Viewer and BigQuery Connection User for the connection identity. Use the IAM Console to grant those roles at their required scopes.

## 4. Create the 40 external tables

1. Open `sql/02_create_biglake_external_tables.sql`.
2. Replace `YOUR_PROJECT_ID` with your real project ID.
3. Replace `YOUR_GCS_BUCKET` with your bucket name.
4. Verify the connection path uses `YOUR_PROJECT_ID.asia-south1.ecommerce_gcs_connection`.
5. Open BigQuery Studio → SQL query editor. Paste the script and click **Run**.
6. Review errors and confirm all 40 external tables appear in `ecommerce_external`.
7. Run a `SELECT * ... LIMIT 10` against a few representative tables from each source domain.

Example query:

```sql
SELECT *
FROM `YOUR_PROJECT_ID.ecommerce_external.orders`
LIMIT 10;
```

A Delta external table reads the current Delta snapshot. It is not a writable BigQuery table. Make Silver changes through Spark/Delta.

## 5. Create 38 native Gold table structures

1. Open `sql/01_create_gold_tables.sql`.
2. Replace `YOUR_PROJECT_ID` with your project ID.
3. Open BigQuery Studio and run the full script.
4. Confirm the 38 expected native tables exist in `ecommerce_gold`.

The SQL uses `CREATE TABLE IF NOT EXISTS`; it does not create the dataset. It creates empty structures only.

## 6. Load / merge Silver into Gold

1. Confirm all 40 external tables query successfully.
2. Confirm all 38 target Gold tables exist.
3. Open `sql/03_initial_and_incremental_gold_merges.sql`.
4. Replace `YOUR_PROJECT_ID` in every fully qualified table path.
5. Run as a multi-statement query in BigQuery Studio.
6. Review the pre-flight counts and every statement's status.
7. If a statement fails, fix the exact mapping/permission/schema issue and rerun after review. MERGE is keyed and designed to be repeatable, but validate results after each run.

Important behaviour from the supplied script:

- It expects 40 external tables and 38 native Gold tables.
- `commission_rules` and `partner_service_areas` are not loaded into the 38-table model. `bank_statement_headers` enriches bank statement lines.
- `dim_date` is generated for 2020–2035; extend the date range if your data falls outside it.
- The script reads all current Silver rows each run and uses `MERGE`; it does not use a source watermark filter.
- It does not delete Gold rows when a source row disappears from Silver.

## 7. Validate Gold

Run row-count and financial checks after MERGE. Examples (adjust names only if you intentionally changed the model):

```sql
SELECT COUNT(*) AS gold_orders FROM `YOUR_PROJECT_ID.ecommerce_gold.fact_orders`;
SELECT COUNT(*) AS gold_order_items FROM `YOUR_PROJECT_ID.ecommerce_gold.fact_order_items`;
SELECT COUNT(*) AS gold_payments FROM `YOUR_PROJECT_ID.ecommerce_gold.fact_payment_transactions`;
SELECT COUNT(*) AS gold_settlements FROM `YOUR_PROJECT_ID.ecommerce_gold.fact_seller_settlement_batches`;

SELECT order_status, COUNT(*) AS orders, SUM(total_amount) AS order_value
FROM `YOUR_PROJECT_ID.ecommerce_gold.fact_orders`
GROUP BY order_status
ORDER BY orders DESC;
```

Use the table definitions in `01_create_gold_tables.sql` as the authoritative Gold schema and the MERGE script as the authoritative source-to-target mapping. Do not copy the old `ecommerce_dw` draft schema; it has been removed because it conflicted with the current `ecommerce_gold` model.

## 8. IAM roles

- BigQuery SQL author: `roles/bigquery.jobUser`, `roles/bigquery.connectionAdmin` to create the connection, `roles/bigquery.connectionUser` to use it, and dataset/table creation permissions. Creating Delta external tables also requires `bigquery.tables.create` and `bigquery.connections.delegate`; BigQuery Admin includes these if a narrowly scoped custom grant is not available.
- BigQuery connection service account: BigQuery Viewer + BigQuery Connection User and the Storage Viewer, Storage Object User and Storage Legacy Bucket Reader roles required for Delta BigLake access.
- Metabase service account: BigQuery Job User at project scope and Data Viewer + Metadata Viewer on `ecommerce_gold` only.

See [IAM matrix](../docs/05-IAM-SERVICE-ACCOUNTS.md).

## 9. Cloud Shell setup / validation

```bash
export PROJECT_ID="YOUR_PROJECT_ID"
export REGION="asia-south1"
gcloud config set project "$PROJECT_ID"
gcloud services enable bigquery.googleapis.com bigqueryconnection.googleapis.com bigquerystorage.googleapis.com
bq ls --project_id="$PROJECT_ID"
bq --location="$REGION" ls "$PROJECT_ID:ecommerce_external"
bq --location="$REGION" ls "$PROJECT_ID:ecommerce_gold"
```

Official references: [BigLake Delta external tables](https://cloud.google.com/bigquery/docs/create-delta-lake-table), [Create Cloud Resource connection](https://cloud.google.com/bigquery/docs/create-cloud-resource-connection), [Create BigQuery datasets](https://cloud.google.com/bigquery/docs/datasets).
