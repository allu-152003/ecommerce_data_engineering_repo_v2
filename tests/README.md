# Validation and testing

This repository includes generator-side business validation in `data-generation/validate_business_data.py`. The GCP pipeline still requires live integration testing against your SQL Server and GCP project.

## Local source validation

From `data-generation/` after installing requirements and configuring SQL Server:

```powershell
python validate_business_data.py
```

## Airflow validation

- `docker compose config` succeeds.
- All Airflow services are healthy.
- Four SQL Server connections pass a connectivity test.
- Metadata tables are present and seeded in each source DB.
- One OMS DAG run creates GCS Parquet and updates audit/watermark only after successful object verification.

## Silver validation

- All four notebooks execute on the selected Dataproc image/Delta component.
- All 40 table paths have a valid Delta `_delta_log`.
- Primary-key nulls and duplicate keys are measured.
- Quarantine counts are reviewed.
- Source/Bronze/Silver row counts and selected business totals are compared.

## Gold validation

- 40 external tables exist and query successfully.
- 38 native Gold tables exist.
- MERGE script completes.
- Fact totals, payment reconciliation, seller settlements, COD collections/remittances and shipment counts are reconciled against Silver.

## Metabase validation

- BigQuery connection succeeds.
- Metabase only syncs `ecommerce_gold`.
- Saved questions and dashboards persist after container recreation.
- KPI results are compared with direct BigQuery queries.

Do not report a stage as complete until its live validation checklist has passed.
