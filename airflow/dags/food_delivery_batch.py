from datetime import datetime, timedelta, timezone
from airflow import DAG
from airflow.operators.bash import BashOperator

ROOT="/opt/project"
PY="/opt/airflow/pipeline-venv/bin/python"
DBT="/opt/airflow/pipeline-venv/bin/dbt"
with DAG("food_delivery_batch",start_date=datetime(2026,1,1,tzinfo=timezone.utc),
         schedule="@daily",catchup=False,max_active_runs=1,
         default_args={"retries":1,"retry_delay":timedelta(minutes=5)},
         tags=["uci292","food-delivery"]) as dag:
    raw=BashOperator(task_id="reload_raw",bash_command=f"cd {ROOT} && {PY} -m scripts.load_raw")
    core=BashOperator(task_id="build_dbt_core",bash_command=f"cd {ROOT}/dbt && {DBT} build --profiles-dir /opt/dbt-profile --exclude tag:ai")
    ai=BashOperator(task_id="enrich_reviews",bash_command=f"cd {ROOT} && {PY} -m ai.enrich_reviews")
    marts=BashOperator(task_id="dbt_build_ai",bash_command=f"cd {ROOT}/dbt && {DBT} build --profiles-dir /opt/dbt-profile --select tag:ai")
    raw >> core >> ai >> marts
