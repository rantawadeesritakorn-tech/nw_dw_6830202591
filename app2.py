from pathlib import Path

import duckdb
import streamlit as st

database_path = Path(__file__).resolve().parent / "northwind_dw.duckdb"
schemas = {
    "raw": ("raw",),
    "staging": ("staging", "main_staging"),
    "warehouse": ("warehouse", "main_warehouse"),
}

st.set_page_config(page_title="คลังข้อมูล Northwind", layout="wide")
st.markdown(
    "<h1 style='color: pink;'>Hello world:</h1>"
    "<h2 style='color: yellow;'>This is my streamlit app:</h2>"
    "<h3 style='color: skyblue;'>Miss Rantawadee Sritakorn ID: 683020259-1</h3>",
    unsafe_allow_html=True,
)
st.title("คลังข้อมูล Northwind")
st.subheader("ตารางในคลังข้อมูล")
st.caption("รายชื่อตารางแยกตาม schema")

if not database_path.exists():
    st.error(f"ไม่พบไฟล์ฐานข้อมูล: {database_path}")
    st.stop()

connection = duckdb.connect(str(database_path), read_only=True)
try:
    table_metadata = connection.execute(
        """
        select table_schema, table_name
        from information_schema.tables
        where table_schema in (
            'raw', 'staging', 'warehouse', 'main_staging', 'main_warehouse'
        )
        order by table_schema, table_name
        """
    ).fetchall()
finally:
    connection.close()

table_names = {schema_name: [] for schema_name in schemas}
for actual_schema, table_name in table_metadata:
    schema_name = next(
        name for name, actual_names in schemas.items()
        if actual_schema in actual_names
    )
    table_names[schema_name].append(table_name)

schema_columns = st.columns(len(schemas))
for column, (schema_name, names) in zip(schema_columns, table_names.items()):
    with column:
        st.subheader(f"schema {schema_name}")
        st.caption(f"{len(names)} ตาราง")
        if names:
            st.markdown("\n".join(f"- `{name}`" for name in names))
        else:
            st.info("ไม่พบตาราง")
