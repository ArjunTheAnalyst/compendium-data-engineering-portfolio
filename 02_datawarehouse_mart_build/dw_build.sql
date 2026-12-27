-- duckdb dw_marts.duckdb ".read dw_build.sql"

-- 01_create_star_schema_files
.read 01_create_tables_dw.sql

-- 02_load_data_into_star_schema_files
.read 02_load_schema_dw.sql

-- 03_create_flat_mart
.read 03_create_flat_mart.sql

-- 04_create_skills_mart
.read 04_create_skills_mart.sql

-- 05_create_company_mart
.read 05_create_company_mart.sql

-- 06_create_priority_mart
.read 06_create_priority_mart.sql

-- 07_update_priority_mart
.read 07_update_priority_mart.sql 