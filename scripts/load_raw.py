from pathlib import Path
from ai.connections import connect

def main():
    script=Path(__file__).resolve().parents[1]/"snowflake"/"04_copy.sql"
    with connect() as conn:
        with conn.cursor() as cur:
            for sql in script.read_text().split(";"):
                if sql.strip():
                    cur.execute(sql)
                    print(cur.fetchall())
if __name__=="__main__":
    main()
