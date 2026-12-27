# Airflow quick setup reference

The complete, beginner-oriented instructions are in [README.md](README.md). This file is intentionally a short checklist for operators who already know Docker and Airflow.

1. Copy `.env.example` to `.env` and populate local secrets and GCP project/bucket values.
2. Confirm SQL Server is running and listening on TCP 1433.
3. Build the image: `docker compose build`.
4. Initialize: `docker compose up airflow-init`.
5. Start: `docker compose up -d`.
6. Open `http://localhost:8080`.
7. Create the four SQL Server connections and `google_cloud_default`.
8. Run metadata setup + seed SQL in each of the four databases.
9. Trigger OMS, validate GCS Bronze and source watermarks, then run the other domains.

See [Troubleshooting](../docs/troubleshooting.md) for SQL Server listener, Docker networking, ADC and GCS permission issues.
