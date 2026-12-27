# Dataproc + JupyterLab + PySpark — GCS Bronze to Delta Silver

This folder contains the **four complete domain notebooks** from the original project. Together they cover all 40 business tables. They use table-specific transformations, primary-key validation, quarantine paths, Delta Lake MERGE/upsert logic and a shared Silver metadata Delta table.

## Canonical notebooks (one per source database)

| Notebook | Source tables | Count |
|---|---|---:|
| `notebooks/OMS_DB_Bronze_to_Silver.ipynb` | OMS | 11 |
| `notebooks/PAYMENT_DB_Bronze_to_Silver.ipynb` | Payment | 14 |
| `notebooks/WAREHOUSE_DB_Bronze_to_Silver.ipynb` | Warehouse | 7 |
| `notebooks/LOGISTICS_DB_Bronze_to_Silver.ipynb` | Logistics | 8 |
| **Total** | | **40** |

The older append-only notebook copies were removed from the active repository because they duplicated the complete MERGE notebooks and could append duplicate versions of updated rows. The canonical set is the full initial/incremental MERGE implementation.

## 1. Prerequisites

- GCS Bronze contains Parquet for the tables being processed.
- `dataproc-silver-worker` service account exists.
- It has `roles/dataproc.worker` on the project, Storage Object Viewer on the Bronze bucket, and Storage Object User on the Silver bucket/prefix. See [IAM matrix](../docs/05-IAM-SERVICE-ACCOUNTS.md).
- Dataproc image version supports both the Delta Lake optional component and Jupyter. Current Google documentation lists Delta Lake support for image version 2.2.46 and later; check the latest compatible image version and security guidance before cluster creation.

## 2. Create a Dataproc cluster in Google Cloud Console UI

1. Select the project.
2. Open **Dataproc → Clusters** (the product may appear as Managed Service for Apache Spark in updated Console navigation).
3. Click **Create cluster** and choose the standard cluster on Compute Engine.
4. Set a cluster name such as `ecommerce-silver-jupyter`.
5. Choose region `asia-south1` and a zone in that region.
6. Select a supported Dataproc image version compatible with the notebook Spark/Delta APIs. Prefer a currently supported image (Google's release notes recommend 2.3 and later for security compliance); do not copy an old patch version blindly.
7. Select a small master/worker configuration for the first 1 GB pilot. The original example used `n2-standard-4` and a 50 GB standard boot disk; use a smaller or single-node configuration if the Console allows and it meets your Spark memory needs. Do not create a large cluster for a small pilot.
8. Expand **Additional configuration → Optional components**. Select **Jupyter** and **Delta**.
9. Enable **Component Gateway** so the Jupyter web interface is reachable through the Console proxy.
10. Select the staging bucket if prompted. Use the same GCS project/region where possible.
11. The Console may not expose a custom VM service-account selector for this cluster flow. If you create the cluster in the UI, it can use the default Compute Engine service account after you grant it the required IAM roles. To attach the dedicated `dataproc-silver-worker` identity, use the Cloud Shell command in section 3 (the CLI supports `--service-account`). Before running it, grant your human user `roles/iam.serviceAccountUser` on that service account.
12. Review the estimated configuration/cost and click **Create**.

Google's UI currently places Optional components under Additional configuration. The Jupyter optional component requires Component Gateway; the JupyterLab web UI is served through that gateway.

## 3. Create the cluster with Cloud Shell CLI (custom service account)

Set variables in Cloud Shell:

```bash
export PROJECT_ID="YOUR_PROJECT_ID"
export PROJECT_NUMBER="YOUR_PROJECT_NUMBER"
export REGION="asia-south1"
export ZONE="asia-south1-b"
export BUCKET="YOUR_GCS_BUCKET"
export CLUSTER="ecommerce-silver-jupyter"
export DATAPROC_SA="dataproc-silver-worker@${PROJECT_ID}.iam.gserviceaccount.com"
gcloud config set project "$PROJECT_ID"
```

The following is an example single-node pilot cluster. Confirm the chosen image version and Delta component support before running:

```bash
gcloud dataproc clusters create "$CLUSTER" \
  --region="$REGION" \
  --zone="$ZONE" \
  --single-node \
  --master-machine-type=n2-standard-4 \
  --master-boot-disk-type=pd-standard \
  --master-boot-disk-size=50GB \
  --image-version=2.3-debian12 \
  --optional-components=JUPYTER,DELTA \
  --enable-component-gateway \
  --bucket="$BUCKET" \
  --service-account="$DATAPROC_SA" \
  --scopes=https://www.googleapis.com/auth/cloud-platform \
  --max-idle=1h
```

If the selected image version is unavailable or does not support a component, select a supported image version from the Dataproc documentation and retry. The `--max-idle` flag is a cost-control guard; verify that it does not stop the cluster while you are actively using it.

## 4. Grant the Dataproc service account GCS access

**Simple pilot (one bucket):** because Bronze and Silver are prefixes in the same bucket, grant `roles/storage.objectUser` on that bucket. This permits object reads and writes across the bucket and is broader than the production least-privilege design.

```bash
gcloud storage buckets add-iam-policy-binding "gs://${BUCKET}" \
  --member="serviceAccount:${DATAPROC_SA}" \
  --role="roles/storage.objectUser"
```

**Production-style split (separate buckets or managed folders):** grant `roles/storage.objectViewer` on Bronze and `roles/storage.objectUser` on Silver. Replace `BRONZE_BUCKET` and `SILVER_BUCKET` with actual bucket names if you use two buckets:

```bash
gcloud storage buckets add-iam-policy-binding "gs://${BRONZE_BUCKET}" \
  --member="serviceAccount:${DATAPROC_SA}" \
  --role="roles/storage.objectViewer"

gcloud storage buckets add-iam-policy-binding "gs://${SILVER_BUCKET}" \
  --member="serviceAccount:${DATAPROC_SA}" \
  --role="roles/storage.objectUser"
```

For least privilege, use GCS managed folders or separate Bronze and Silver buckets so the worker has read-only Bronze access and write access only to Silver.

## 5. Open JupyterLab from the Console

1. Open **Dataproc → Clusters**.
2. Click the cluster name.
3. Confirm the cluster status is **Running**.
4. Open **Web Interfaces** (sometimes shown as Component Gateway links).
5. Click **JupyterLab**. If the link is missing, check that Jupyter was selected and Component Gateway was enabled when the cluster was created.
6. In JupyterLab, open the file browser.
7. Upload the four `.ipynb` files from `dataproc-silver/notebooks/`.
8. Open each notebook and select the **PySpark** kernel.
9. In the configuration cell, set `bucket = "YOUR_GCS_BUCKET"` to your actual bucket name. The same value is used to construct Bronze, Silver, metadata and quarantine paths.
10. Run the first setup/configuration cells. Confirm `spark.version` prints and `DeltaTable` imports.

The Jupyter optional component provides a PySpark kernel. The Dataproc GCS connector is preinstalled, so notebooks can use `gs://` paths directly; do not mount GCS with FUSE for these notebook paths.

## 6. Recommended notebook execution order

1. Run OMS notebook from top to bottom.
2. Inspect counts, rejected/quarantined records, Delta `_delta_log` and Silver metadata.
3. Run Payment notebook.
4. Run Warehouse notebook.
5. Run Logistics notebook.
6. Confirm each expected Silver table directory contains `_delta_log/` and data files.
7. Confirm the shared metadata path exists at `silver/_control/silver_metadata_watermark/`.
8. Review table-level counts and quarantine outputs before creating BigLake external tables.

Do not skip cells or run the four notebooks simultaneously during the first test: they share the Silver control metadata table.

## 7. Silver storage layout

```text
gs://YOUR_GCS_BUCKET/silver/
  oms_db/<table>/_delta_log/
  payment_db/<table>/_delta_log/
  warehouse_db/<table>/_delta_log/
  logistics_db/<table>/_delta_log/
  _control/silver_metadata_watermark/
  _quarantine/<database>/<table>/
```

## 8. What the notebooks implement

- Per-table primary key and watermark configuration.
- Full snapshot for tables without a reliable incremental timestamp.
- Incremental Bronze filtering for tables with a configured watermark.
- Table-specific cleanup, type normalization and business-derived fields.
- Primary-key null handling and quarantine output.
- Duplicate resolution using primary key/timestamp where implemented.
- Delta Lake MERGE for initial create and later upserts.
- Metadata/watermark updates after successful Silver writes.

Read [SILVER_LAYER_DOCUMENTATION.md](SILVER_LAYER_DOCUMENTATION.md) for the table-by-table transformation inventory.

## 9. Important validation caveats

- The notebooks passed Python cell syntax checks during repository cleanup; they have not been executed on your live Dataproc cluster.
- Check each notebook's `bucket` value before running.
- Validate that the Delta component version is compatible with the Spark runtime and that the notebook's Delta API calls work on the chosen image.
- Compare Silver row counts with Bronze, then validate key uniqueness, null keys, business totals and quarantine counts.
- The Silver metadata table stores one record per table name. Current business table names are unique across the four databases; if you add same-named tables later, include the database name in the metadata key.
- The Dataproc cluster is billable while running. Delete it after the notebook work is complete.

Official references: [Dataproc Jupyter component](https://cloud.google.com/dataproc/docs/concepts/components/jupyter), [Delta Lake component](https://cloud.google.com/dataproc/docs/concepts/components/delta), [Dataproc service accounts](https://cloud.google.com/dataproc/docs/concepts/configuring-clusters/service-accounts).
