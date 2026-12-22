# Architecture and grain
```mermaid
flowchart TD
  S3[Seven immutable CSV feeds in S3] --> R[Snowflake RAW via COPY]
  R --> S[dbt STAGING: cast, normalize, deduplicate]
  S --> M[dbt MARTS: dimensions, incremental facts, aggregates]
  S --> A[OpenAI review classification]
  A --> E[AI.REVIEW_ENRICHED]
  E --> I[MART_REVIEW_INSIGHTS]
  M --> UI[Streamlit read-only aggregate reports]
  I --> UI
```
Airflow runs COPY, core dbt, review enrichment, then AI marts. Raw contains file name, file row number and load timestamp. The source contract is immutable CSV objects and monotonically increasing business updated_at for each key. Corrections use new files; hard deletes and same-timestamp conflicting payloads are outside this demo contract. Rebuild facts only for newer per-key versions; full refresh for historical repair. Fact orders grain = order; fact items grain = order line. GMV is delivered-order total only; cancellation rate uses all orders; AOV uses delivered orders; SLA is elapsed order-to-delivery minutes. Restaurant ratings use review average without multiplying order rows. Sample data is synthetic; no production throughput is claimed. The Text-to-SQL app routes natural language to a finite allowlist; unsupported filters/questions are rejected by design. No arbitrary SQL, RAG or personal data access.
