# UCI-292 — Food Delivery AI Analytics Pipeline

Training-scale implementation of AWS S3 → Snowflake → dbt → AI analytics, orchestrated with Airflow. Seven synthetic CSV feeds, not the original Zomato dataset. See docs/ARCHITECTURE.md for grain and semantics and docs/ACCEPTANCE_CHECKLIST.md for status.

## Quick offline checks (no cloud accounts)
From the repository root:
```powershell
python -m compileall -q ai scripts airflow app.py tests
python -m unittest discover -s tests -v
```

## Integration runbook
Use an authorized isolated sandbox. Cloud/API usage may incur charges. Never commit credentials. 
1. Create an approved S3 bucket and read-only role. Adapt aws/s3_read_policy.template.json. Upload each CSV as s3://YOUR_BUCKET/uci292/raw/ENTITY/initial.csv, e.g. orders/initial.csv. Use distinct object names for later changes, never overwrite loaded objects.
2. As admin run snowflake/01_setup.sql. Replace placeholders in 02_s3_integration.sql, create integration and run DESC; configure AWS trust with returned ARN and external ID, then create stage and LIST. Run 03_raw_tables.sql. Assign UCI292_PIPELINE to an authorized pipeline user and UCI292_READER to a separate least-privilege user (no other data roles). Use a private approved dataset; never send real customer review text to an external API without authorization.
3. Create a Python virtual environment and install requirements.txt. Copy .env.example to .env and populate locally. For manual commands set the corresponding environment variables in your shell (the app does not automatically load .env). Copy dbt/profiles.yml.example to a local directory as profiles.yml. Use that directory with --profiles-dir. 
4. Run `python -m scripts.load_raw`. From dbt/ run `dbt debug --profiles-dir PATH`, `dbt build --profiles-dir PATH --exclude tag:ai`. Check raw counts (2 users/restaurants/food/menu/reviews; 3 orders and order_items), then check analytics/business_queries.sql (AI query pending).
5. From repository root run `python -m ai.enrich_reviews`. From dbt/ run `dbt build --profiles-dir PATH --select tag:ai` and `dbt docs generate --profiles-dir PATH`. Inspect review sentiment results. First build all marts then run snowflake/05_reader_grants.sql as admin; verify reader cannot access RAW or detailed tables. Reapply grants if necessary after rebuild.
6. Run `streamlit run app.py` in the repo root. Example questions: total revenue by city, cancellation rate by city, restaurant revenue, delivery SLA, review sentiment, customer activity by age segment. Try "delete all orders" and verify rejection; the app executes only approved aggregate queries. 
7. For local orchestration, populate .env then `docker compose up --build`. Open localhost:8080 and use standalone credentials printed by Airflow. Trigger food_delivery_batch manually before unpausing its daily schedule; confirm all four tasks succeed. This standalone config is for local development, not production. Stop with docker compose down. Pipeline dependencies are installed separately from Airflow.
8. Test incremental load by uploading a new uniquely named CSV with a newer updated_at for an existing order and a consistent item update, then rerun the job; verify no duplicate keys and expected new totals. Re-run same inputs to verify idempotency. Use a test account and avoid concurrent manual/job runs. Track actual execution evidence in docs/ACCEPTANCE_CHECKLIST.md.

## References
- https://docs.snowflake.com/en/user-guide/data-load-s3-config-storage-integration
- https://docs.getdbt.com/reference/resource-configs/snowflake-merge-behavior
- https://airflow.apache.org/docs/apache-airflow/2.10.5/start/index.html

Runtime and integration validation is pending. No RAG implementation in this Story; constrained Text-to-SQL covers the core supported reporting intents.
