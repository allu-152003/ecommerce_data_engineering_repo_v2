# 05 — IAM and service-account matrix

Use separate identities for separate stages. Do not use the project Owner account as a runtime identity. Grant roles at the narrowest practical scope.

| Identity | Created by | Required access | Scope | Used by |
|---|---|---|---|---|
| Human project administrator | User/org | Project creation/billing/API enablement and resource administration roles as required | Project/billing account | GCP Console and Cloud Shell setup only |
| `airflow-bronze-writer@PROJECT_ID.iam.gserviceaccount.com` | User | `roles/storage.objectUser` | Bronze bucket (or Bronze managed folder) | Airflow local Docker via ADC impersonation |
| Local developer user | Existing Google user | `roles/iam.serviceAccountTokenCreator` on the Airflow SA; only required development permissions | On `airflow-bronze-writer` SA | Allows local ADC impersonation |
| `dataproc-silver-worker@PROJECT_ID.iam.gserviceaccount.com` | User | `roles/dataproc.worker` | Project | Dataproc cluster VM identity |
| Dataproc worker SA | User | `roles/storage.objectViewer` | Bronze bucket/folder | Read Bronze Parquet |
| Dataproc worker SA | User | `roles/storage.objectUser` | Silver bucket/folder | Write/update Delta data and `_delta_log` |
| Dataproc service agent `service-PROJECT_NUMBER@dataproc-accounts.iam.gserviceaccount.com` | Google-managed | `roles/dataproc.serviceAgent` | Project | Dataproc control plane; normally auto-provisioned |
| BigQuery Cloud Resource connection SA | Google-managed, created with connection | `roles/bigquery.viewer`, `roles/bigquery.connectionUser`, `roles/storage.viewer`, `roles/storage.objectUser`, and `roles/storage.legacyBucketReader` | Project/connection/Silver bucket as required | BigLake Delta external tables |
| BigQuery SQL author | Existing user/group | `roles/bigquery.jobUser`, `roles/bigquery.connectionAdmin` for creating the connection, and `roles/bigquery.connectionUser` to use it; dataset create/data editor permissions | Project/datasets/connection | Creates datasets, external tables, Gold DDL and runs MERGE SQL |
| `metabase-bigquery@PROJECT_ID.iam.gserviceaccount.com` | User | `roles/bigquery.jobUser` | Project | Runs Metabase BigQuery query jobs |
| Metabase SA | User | `roles/bigquery.dataViewer` and `roles/bigquery.metadataViewer` | `ecommerce_gold` dataset only | Reads Gold tables in Metabase |

## Notes by identity

### Airflow local Docker

The local Airflow containers run on your Windows PC. They do not automatically inherit a GCP VM service account. Use `gcloud auth application-default login --impersonate-service-account=...` and mount the local ADC file into containers. The human developer must be allowed to impersonate the Airflow service account with `roles/iam.serviceAccountTokenCreator` on that service account.

### Dataproc service agent vs Dataproc VM service account

These are different identities. Google manages the Dataproc service agent for control-plane operations. Your Spark jobs run as the VM service account selected for the cluster. Do not grant the service agent broad GCS data access just because Spark cannot read a bucket; grant the VM service account the Bronze/Silver bucket roles. The human creating the cluster also needs `roles/iam.serviceAccountUser` on the selected VM service account so it can attach that identity.

### BigLake connection identity

When you create the BigQuery Cloud Resource connection, the human creator needs BigQuery Connection Admin (`roles/bigquery.connectionAdmin`) and Storage Object Viewer on the bucket. Open its details and copy the generated service account. For Delta BigLake queries, Google documents BigQuery Viewer and BigQuery Connection User for the connection identity, plus Storage Viewer, Storage Object User and Storage Legacy Bucket Reader on the bucket. Grant these to the exact generated identity at the documented scopes. Do not use the Dataproc or Metabase account for this. The human users who query the connection also need permission to use that connection.

### Metabase

Metabase reads native Gold tables only. It needs BigQuery Job User at project scope and Data Viewer + Metadata Viewer on `ecommerce_gold`. It does not need write permissions, Dataproc permissions or GCS Silver permissions. The Metabase BigQuery driver uses a service-account JSON credential; secure it carefully and never commit it.

## Cloud Shell examples for IAM grants

Set these variables in Cloud Shell first (use the real project/bucket values):

```bash
export PROJECT_ID="YOUR_PROJECT_ID"
export BUCKET="YOUR_GCS_BUCKET"
export AIRFLOW_SA="airflow-bronze-writer@${PROJECT_ID}.iam.gserviceaccount.com"
export DATAPROC_SA="dataproc-silver-worker@${PROJECT_ID}.iam.gserviceaccount.com"
export METABASE_SA="metabase-bigquery@${PROJECT_ID}.iam.gserviceaccount.com"
```

Grant Dataproc worker role to the cluster runtime service account:

```bash
gcloud projects add-iam-policy-binding "$PROJECT_ID" \
  --member="serviceAccount:${DATAPROC_SA}" \
  --role="roles/dataproc.worker"
```

For a one-bucket learning pilot, grant the Airflow and Dataproc identities object access at bucket scope. This is convenient but broader than separate managed-folder permissions:

```bash
gcloud storage buckets add-iam-policy-binding "gs://${BUCKET}" \
  --member="serviceAccount:${AIRFLOW_SA}" \
  --role="roles/storage.objectUser"

gcloud storage buckets add-iam-policy-binding "gs://${BUCKET}" \
  --member="serviceAccount:${DATAPROC_SA}" \
  --role="roles/storage.objectUser"
```

Allow the human user to attach the Dataproc service account (replace the email):

```bash
gcloud iam service-accounts add-iam-policy-binding "$DATAPROC_SA" \
  --member="user:YOUR_GOOGLE_LOGIN_EMAIL" \
  --role="roles/iam.serviceAccountUser"
```

For Metabase, grant BigQuery Job User at project scope. Grant Data Viewer and Metadata Viewer on the `ecommerce_gold` dataset using **BigQuery Studio → ecommerce_gold → Sharing/Permissions** (dataset-level IAM is easier to verify in the UI).

```bash
gcloud projects add-iam-policy-binding "$PROJECT_ID" \
  --member="serviceAccount:${METABASE_SA}" \
  --role="roles/bigquery.jobUser"
```

For the BigLake connection service account, copy the generated email from BigQuery → Connections → `ecommerce_gcs_connection` → Connection info. Do not guess the email. Grant the required project and bucket roles shown in the BigLake guide and the current Google documentation.

## Console path to grant a role

1. Open **IAM & Admin → IAM** (for project-scope roles), or open **Cloud Storage → Buckets → your bucket → Permissions** (for bucket-scope roles).
2. Click **Grant access**.
3. Enter the exact service-account email shown in the Service Accounts or BigQuery Connection details page.
4. Select the role and confirm the scope.
5. Save.
6. Return to the identity's details and verify the grant.

For dataset-level BigQuery permissions: open **BigQuery Studio → Explorer → project → ecommerce_gold → Sharing/Permissions** and add the Metabase service account with Data Viewer and Metadata Viewer.

Official references: [Service account creation](https://cloud.google.com/iam/docs/service-accounts-create), [BigLake connection setup](https://cloud.google.com/bigquery/docs/create-cloud-resource-connection), [Dataproc service accounts](https://cloud.google.com/dataproc/docs/concepts/configuring-clusters/service-accounts).
