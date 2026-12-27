# Screenshots guide

The repository is prepared for screenshots you add. Keep screenshots in the relevant subfolder and redact secrets before committing.

- Airflow: `docs/screenshots/airflow/` (Docker, login, DAG list, connections, successful run, GCS output).
- GCP Console: create `docs/screenshots/gcp/` and add project, billing, APIs, bucket IAM, service accounts, Dataproc cluster, JupyterLab, BigLake connection and BigQuery dataset screenshots.
- Metabase: add `metabase/dashboards/screenshots/` for database connection, saved questions and dashboards.

Use descriptive filenames such as `gcp-01-project-selector.png`. Never include a service-account JSON key, private key, passwords, access tokens, or unredacted personal email addresses.
