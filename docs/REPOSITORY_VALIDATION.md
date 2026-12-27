# Repository validation report

This report records static checks performed while cleaning the uploaded ZIP. It is not a claim that the cloud pipeline has been deployed or executed.

## Static checks passed

- Python syntax compilation for the data-generation package.
- Python syntax compilation for all active Airflow DAG files.
- JSON parsing and Python code-cell compilation for all four canonical Dataproc notebooks.
- Confirmed the four Silver notebooks cover 40 unique source tables.
- Confirmed 40 BigLake external-table definitions match the 40 Silver notebook table names.
- Confirmed 38 native Gold table definitions match 38 Gold MERGE targets.
- YAML parsing for the Airflow and Metabase Docker Compose files.
- Relative Markdown link checks.
- Secret/account-value scan for the old hardcoded SQL password and account-specific project/bucket identifiers.

## Not run / still requires your environment

- Docker image build and Airflow service startup.
- SQL Server connectivity from the Airflow worker container.
- Generator execution against the user's SQL Server instance.
- Airflow UI connection tests and real GCS upload.
- Dataproc cluster creation and notebook execution.
- BigLake external table creation and query execution.
- BigQuery Gold DDL/MERGE execution and reconciliation.
- Metabase BigQuery connection and saved dashboard verification.

## Known deployment-specific checks

1. Confirm SQL Server is listening on the TCP port configured in the Airflow connections.
2. Replace all `YOUR_PROJECT_ID`, `YOUR_PROJECT_NUMBER` and `YOUR_GCS_BUCKET` placeholders.
3. Verify the selected Dataproc image supports the Delta and Jupyter optional components and that the notebook Delta APIs match that runtime.
4. Verify BigQuery connection and service-account IAM grants against the selected project, region and bucket.
5. Run the 1 GB pilot before increasing generator volume or Dataproc cluster size.
