# UCI-292 validation checklist

- [x] Seven synthetic CSV inputs and source schema definitions
- [x] SQL setup, IAM templates and COPY scripts
- [x] dbt staging, dimensions, incremental facts, marts, data tests and documentation definitions
- [x] OpenAI review enrichment implementation with strict schema checks
- [x] Streamlit constrained Text-to-SQL implementation with aggregate query allowlist and separate read-only role
- [x] Airflow DAG and local Docker configuration
- [x] Offline unit tests and CI workflow
- [ ] AWS S3 role integration and raw load executed
- [ ] dbt debug, parse/build, data tests and docs generation executed on Snowflake
- [ ] Incremental update tested with a new immutable file / newer updated_at
- [ ] Review enrichment invoked against OpenAI and AI mart built
- [ ] Reader-only role verified; Streamlit UI exercised against Snowflake
- [ ] Airflow DAG executed end to end
- [ ] PR raised and approved per team workflow

Offline tests validate fixtures and Python guardrails, not external execution. Optional RAG is deferred. Close only when agreed acceptance checks are verified or explicitly waived by the owner.
