import os

def connect(read_only=False):
    import snowflake.connector
    prefix = "SNOWFLAKE_READ_" if read_only else "SNOWFLAKE_"
    return snowflake.connector.connect(
        account=os.environ["SNOWFLAKE_ACCOUNT"],
        user=os.environ[prefix+"USER"], password=os.environ[prefix+"PASSWORD"],
        role="UCI292_READER" if read_only else "UCI292_PIPELINE",
        warehouse="UCI292_WH", database="UCI292", schema="MARTS",
        session_parameters={"STATEMENT_TIMEOUT_IN_SECONDS": 60},
    )
