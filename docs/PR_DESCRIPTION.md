## UCI-292 — Food Delivery AI Analytics Pipeline

### Changes
- Added seven synthetic source datasets, Snowflake setup and secure S3 ingestion templates.
- Added dbt staging, fact/dimension models, merge-based incremental processing, reporting marts and data tests.
- Added OpenAI customer review sentiment/topic enrichment and review insights mart.
- Added Streamlit natural-language analytics with an approved read-only SQL allowlist and a separate aggregate-only reader.
- Added Dockerized Airflow DAG, analytical SQL, architecture, runbook and acceptance checklist.

### Validation
- Offline Python checks and synthetic data tests included.
- AWS, Snowflake, dbt, OpenAI, Streamlit and Airflow runtime integration checks remain pending in an authorized environment.

Jira: UCI-292
