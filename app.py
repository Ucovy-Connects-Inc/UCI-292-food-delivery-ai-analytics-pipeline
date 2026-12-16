import streamlit as st
import pandas as pd
from ai.text_to_sql import generate_sql, execute_sql

st.set_page_config(page_title="Food Delivery Analytics", layout="wide")
st.title("Food Delivery AI Analytics")
st.caption("Read-only, approved aggregate reports. Custom filters are not supported.")
q=st.text_input("Ask a question", placeholder="What is total revenue by city?")
if st.button("Run report") and q.strip():
    try:
        sql=generate_sql(q)
        st.code(sql,language="sql")
        cols,rows=execute_sql(sql)
        df=pd.DataFrame(rows,columns=cols)
        st.dataframe(df,use_container_width=True)
        if len(cols)==2 and not df.empty:
            numeric=pd.to_numeric(df[cols[1]],errors="coerce")
            if numeric.notna().all():
                st.bar_chart(df.assign(**{cols[1]:numeric}).set_index(cols[0]))
    except ValueError as exc:
        st.warning(str(exc))
    except Exception:
        st.error("Report failed. Check service credentials, API access and warehouse logs.")
