# 03 — GCP project, billing, APIs and initial IAM (Console + Cloud Shell)

This guide creates the foundation for Bronze, Silver, BigLake/BigQuery and Metabase. Use one GCP project and one region consistently. The repository examples assume `asia-south1` (Mumbai), but verify current service availability and pricing before choosing it. GCS bucket, BigQuery datasets and BigQuery connection should use compatible locations. Dataset location cannot be changed after creation.

Replace these placeholders before running commands:

```bash
export PROJECT_ID="YOUR_PROJECT_ID"
export PROJECT_NUMBER="YOUR_PROJECT_NUMBER"
export REGION="asia-south1"
export ZONE="asia-south1-b"
export BUCKET="YOUR_GCS_BUCKET"
```

## A. Google Cloud Console UI

### A1. Select or create a project

1. Open the [Google Cloud Console](https://console.cloud.google.com/).
2. Click the project selector at the top of the page.
3. Select your existing project. If you need a new one, choose **New Project**, enter a project name, select the organization/location if applicable, and create it.
4. Re-open the project selector and select the project you will use for this repository.
5. Open **IAM & Admin → Settings** or the project dashboard and copy the **Project ID** and **Project number**. Do not confuse the display name with the Project ID.

### A2. Link billing and create a budget alert

1. Open **Billing** from the navigation menu.
2. Select or create a billing account.
3. Open **My projects** (or the project management section) and link your selected project to the billing account.
4. Open **Billing → Budgets & alerts → Create budget**.
5. Select the project, set a small monthly budget suitable for a learning project, and configure alert thresholds (for example 50%, 80%, 100%).
6. Save the budget. A budget alert notifies you; it does not automatically stop resources or cap charges.

### A3. Enable APIs

1. Open **APIs & Services → Library**.
2. Search each API below, open it, and click **Enable** if it is not already enabled.
3. Wait for each API to finish enabling before moving on.

| API | Why it is needed |
|---|---|
| Cloud Storage | GCS Bronze/Silver objects |
| Dataproc | Spark cluster |
| Compute Engine | Dataproc VM resources |
| BigQuery | Datasets, tables and queries |
| BigQuery Connection | BigLake Cloud Resource connection |
| BigQuery Storage | BigQuery data access/clients |
| IAM | Service accounts and policy management |
| IAM Service Account Credentials | Service-account impersonation |
| Cloud Resource Manager | Project metadata/IAM operations |
| Service Usage | API management |
| Cloud Logging | Service and job logs |
| Cloud Monitoring | Metrics and alerts |

### A4. Create service accounts

Use **IAM & Admin → Service Accounts → Create service account**. Create the following dedicated identities (exact names are suggested; change if you already created them):

1. `airflow-bronze-writer` — local Airflow development identity for GCS Bronze writes.
2. `dataproc-silver-worker` — Dataproc VM identity for reading Bronze and writing Silver.
3. `metabase-bigquery` — Metabase read-only BigQuery identity.
4. BigQuery will automatically create a service identity for the Cloud Resource connection when you create that connection. Do not create a replacement for it.

For each user-created account: enter a display name and description → **Create and continue** → assign only the roles specified in [the IAM matrix](05-IAM-SERVICE-ACCOUNTS.md) → **Done**.

Do not create or download service-account keys for Airflow or Dataproc. Use local ADC impersonation for Airflow development and an attached service account for Dataproc. Metabase's BigQuery connector currently requires a service-account JSON credential; create one only for the dedicated Metabase account and store it securely outside Git.

## B. Cloud Shell CLI equivalent

Open **Cloud Shell** using the terminal icon in the Console. Cloud Shell already includes `gcloud`.

```bash
gcloud config set project "$PROJECT_ID"
gcloud config set dataproc/region "$REGION"
gcloud config get-value project

gcloud services enable \
  storage.googleapis.com \
  dataproc.googleapis.com \
  compute.googleapis.com \
  bigquery.googleapis.com \
  bigqueryconnection.googleapis.com \
  bigquerystorage.googleapis.com \
  iam.googleapis.com \
  iamcredentials.googleapis.com \
  cloudresourcemanager.googleapis.com \
  serviceusage.googleapis.com \
  logging.googleapis.com \
  monitoring.googleapis.com
```

Create the three user-managed accounts (if they do not already exist):

```bash
gcloud iam service-accounts create airflow-bronze-writer \
  --display-name="Airflow Bronze writer"

gcloud iam service-accounts create dataproc-silver-worker \
  --display-name="Dataproc Silver worker"

gcloud iam service-accounts create metabase-bigquery \
  --display-name="Metabase BigQuery reader"
```

Get the actual emails from **IAM & Admin → Service Accounts**. Never guess the project number or generated service identity email.

## C. Important location rule

Use one region for the GCS bucket, BigQuery datasets, BigQuery connection, and Dataproc cluster where supported. The examples use `asia-south1`. A BigQuery dataset's location is immutable after creation. If your existing dataset is already in another location, adapt all connected resources to that location rather than creating a mismatched connection.

## D. Verify

- [ ] Correct project is selected in Console and Cloud Shell.
- [ ] Billing is linked.
- [ ] Budget alerts are configured.
- [ ] Required APIs are enabled.
- [ ] Three user-managed service accounts exist.
- [ ] No service-account JSON keys are stored in the repository.

Official references: [Create service accounts](https://cloud.google.com/iam/docs/service-accounts-create), [Create buckets](https://cloud.google.com/storage/docs/creating-buckets), [BigQuery datasets](https://cloud.google.com/bigquery/docs/datasets).
