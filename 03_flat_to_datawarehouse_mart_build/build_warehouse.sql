-- duckdb flat_to_warehouse.duckdb ".read build_warehouse.sql"

-- 00_load_data
.read 00_load_data.sql

-- 01_create_tables
.read 01_create_tables.sql

-- 02_populate_company_dim
.read 02_populate_company_dim.sql

-- 03_populate_skills_dim
.read 03_populate_skills_dim.sql

-- 04_job_postings_fact
.read 04_populate_job_postings_fact.sql

-- 05_populate_skills_job_dim
.read 05_populate_skills_job_dim.sql

-- 06_join_query
.read 06_join_query.sql