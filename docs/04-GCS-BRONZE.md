# 04 — GCS Bronze bucket and Airflow GCP authentication

This stage creates the bucket where Airflow stores raw Parquet extracted from the four SQL Server databases.

## A. Create the bucket in Google Cloud Console

1. Select the correct project in the Console.
2. Open **Cloud Storage → Buckets**.
3. Click **Create**.
4. Enter a globally unique bucket name and record it as `YOUR_GCS_BUCKET`.
5. Location type: **Region**. Location: `asia-south1` (or the region selected for your project).
6. Storage class: **Standard** for the active learning pipeline.
7. Access control: **Uniform** (uniform bucket-level access). Keep public access prevention enabled.
8. Choose the default encryption unless your project requires a customer-managed key.
9. Click **Create**.

GCS is object storage. Prefixes such as `bronze/oms_db/` appear like folders but are object-name prefixes, not real directories.

## B. Cloud Shell equivalent

```bash
export REGION="asia-south1"
export BUCKET="YOUR_GCS_BUCKET"
gcloud storage buckets create "gs://${BUCKET}" \
  --location="${REGION}" \
  --uniform-bucket-level-access

gcloud storage buckets describe "gs://${BUCKET}"
```

Optional: create visible prefixes using placeholder objects. The pipeline can also create object prefixes automatically when the first file is uploaded.

```bash
for prefix in oms_db payment_db warehouse_db logistics_db; do
  printf '' | gcloud storage cp - "gs://${BUCKET}/bronze/${prefix}/.keep"
done
```

## C. Grant Airflow Bronze writer access

1. Open **IAM & Admin → Service Accounts** and open `airflow-bronze-writer`.
2. Copy the exact email address.
3. Open **Cloud Storage → Buckets → YOUR_GCS_BUCKET → Permissions**.
4. Click **Grant access**.
5. Add the Airflow service account.
6. Grant **Storage Object User** (`roles/storage.objectUser`) at the bucket level for this learning setup. For stricter production access, use a managed folder or conditional IAM policy scoped to the Bronze prefix.
7. Save.

Cloud Shell equivalent (replace the service account email):

```bash
gcloud storage buckets add-iam-policy-binding "gs://${BUCKET}" \
  --member="serviceAccount:airflow-bronze-writer@${PROJECT_ID}.iam.gserviceaccount.com" \
  --role="roles/storage.objectUser"
```

## D. Configure local ADC impersonation for Airflow Docker

On your Windows PC, open PowerShell (not Cloud Shell):

```powershell
gcloud --version
gcloud auth login
gcloud config set project YOUR_PROJECT_ID

gcloud iam service-accounts add-iam-policy-binding `
  airflow-bronze-writer@YOUR_PROJECT_ID.iam.gserviceaccount.com `
  --member="user:YOUR_GOOGLE_LOGIN_EMAIL" `
  --role="roles/iam.serviceAccountTokenCreator"

gcloud auth application-default login `
  --impersonate-service-account=airflow-bronze-writer@YOUR_PROJECT_ID.iam.gserviceaccount.com
```

This uses Application Default Credentials (ADC) that impersonate the dedicated Airflow writer identity. Do not download a service-account JSON key for Airflow.

The Airflow Compose file mounts `%APPDATA%\gcloud` read-only into `/home/airflow/.config/gcloud`. In `airflow-etl/.env`, set `APPDATA` to your Windows roaming AppData directory if Docker Compose does not resolve it automatically. The environment template contains an example.

## E. Create the Airflow Google Cloud connection

1. Start Airflow and open `http://localhost:8080`.
2. Sign in with the local Airflow administrator configured by the Compose environment.
3. Open **Admin → Connections** (the exact menu placement can vary slightly by Airflow UI version).
4. Click **Add connection**.
5. Connection ID: `google_cloud_default`.
6. Connection type: **Google Cloud**.
7. Leave Keyfile JSON and Keyfile Path empty so the provider uses the mounted ADC file.
8. Set Project ID to your GCP project ID if the form exposes the field.
9. Save.

The Airflow DAG common module reads this connection ID from `ECOMMERCE_GCP_CONN_ID`.

## F. Verify Bronze object layout

The common extraction module writes Snappy Parquet under this pattern:

```text
gs://YOUR_GCS_BUCKET/bronze/
  oms_db/<table>/load_date=YYYY-MM-DD/window=<start>_<end>/part-00000.parquet
  payment_db/<table>/...
  warehouse_db/<table>/...
  logistics_db/<table>/...
```

Verify in **Cloud Storage → Buckets → YOUR_GCS_BUCKET → bronze** after the OMS DAG succeeds.

## G. Cloud Shell identity test

```bash
gcloud auth list
gcloud storage ls "gs://${BUCKET}/bronze/"
```

For Airflow, run a DAG only after the `google_cloud_default` connection and service-account impersonation are configured. See [Airflow setup](../airflow-etl/README.md).
