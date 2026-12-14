from pathlib import Path

import duckdb
import streamlit as st

st.set_page_config(page_title="Northwind", layout="wide")

st.title("Hello World This is my first Streamlit app :green[นรมณ พวงศรีเคน] ID 683020250-9")
st.header("คลังข้อมูล Northwind")

DB_PATH = str(Path(__file__).resolve().parent / "northwind.duckdb")
con = duckdb.connect(DB_PATH, read_only=True)

# รายการตาราง + จำนวนคอลัมน์
tables = con.execute("""
    SELECT t.table_schema AS schema,
           t.table_name   AS "table",
           t.table_type   AS type,
           COUNT(c.column_name) AS columns
    FROM information_schema.tables t
    LEFT JOIN information_schema.columns c
      ON c.table_schema = t.table_schema AND c.table_name = t.table_name
    WHERE t.table_schema NOT IN ('information_schema', 'pg_catalog')
    GROUP BY 1, 2, 3
    ORDER BY 1, 2
""").df()

# จำนวนแถวของแต่ละตาราง
tables["rows"] = [
    con.execute(f'SELECT COUNT(*) FROM "{s}"."{t}"').fetchone()[0]
    for s, t in zip(tables["schema"], tables["table"])
]
tables = tables[["schema", "table", "type", "rows", "columns"]]

st.subheader("ตารางในคลังข้อมูล")

# ตัวเลขสรุปต่อ schema
summary = tables.groupby("schema").size()
cols = st.columns(len(summary))
for col, (name, n) in zip(cols, summary.items()):
    col.caption(f"schema {name}")
    col.markdown(f"### {n} ตาราง")

# ตารางรายการ
st.dataframe(tables, use_container_width=True, hide_index=True)