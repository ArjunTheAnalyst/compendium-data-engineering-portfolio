-- 02_load_data_into_star_schema_files

-- company_dim
SELECT '=== loading company_dim ===' AS info_message;

INSERT INTO company_dim (
    company_id,
    name,
    link,
    link_google,
    thumbnail
)

SELECT
    company_id,
    name,
    link,
    link_google,
    thumbnail
FROM
    read_csv('https://storage.googleapis.com/sql_de/company_dim.csv', AUTO_DETECT = TRUE, HEADER = TRUE);


-- skills_dim
SELECT '=== loading skills_dim ===' AS info_message;

INSERT INTO skills_dim (
    skill_id,
    skills,
    type
)

SELECT
    skill_id,
    skills,
    type
FROM
    read_csv('https://storage.googleapis.com/sql_de/skills_dim.csv', AUTO_DETECT = TRUE, HEADER = TRUE);


-- job_postings_fact
SELECT '=== loading job_postings_fact ===' AS info_message;

INSERT INTO job_postings_fact (
    job_id,
    company_id,
    job_title_short,
    job_title,
    job_location,
    job_via,
    job_schedule_type,
    job_work_from_home,
    search_location,
    job_posted_date,
    job_no_degree_mention,
    job_health_insurance,
    job_country,
    salary_rate,
    salary_year_avg,
    salary_hour_avg
)

SELECT
    job_id,
    company_id,
    job_title_short,
    job_title,
    job_location,
    job_via,
    job_schedule_type,
    job_work_from_home,
    search_location,
    job_posted_date,
    job_no_degree_mention,
    job_health_insurance,
    job_country,
    salary_rate,
    salary_year_avg,
    salary_hour_avg
FROM
    read_csv('https://storage.googleapis.com/sql_de/job_postings_fact.csv', AUTO_DETECT = TRUE, HEADER = TRUE);


-- skills_job_dim
SELECT '=== loading skills_job_dim ===' AS info_message;

INSERT INTO skills_job_dim (
    job_id,
    skill_id
)

SELECT
    job_id,
    skill_id
FROM
    read_csv('https://storage.googleapis.com/sql_de/skills_job_dim.csv', AUTO_DETECT = TRUE, HEADER = TRUE);


-- verify row counts across warehouse tables
SELECT 
    'company_dim' AS table_name,
    COUNT(*) AS records_count
FROM company_dim 

UNION ALL

SELECT 
    'skills_dim' AS table_name,
    COUNT(*) AS records_count
FROM skills_dim

UNION ALL

SELECT 
    'job_postings_fact' AS table_name,
    COUNT(*) AS records_count
FROM job_postings_fact

UNION ALL

SELECT 
    'skills_job_dim' AS table_name,
    COUNT(*) AS records_count
FROM skills_job_dim;


-- referential integrity checks across warehouse tables
SELECT
    'referential integrity check between `job_postings_fact` and `company_dim`' AS info_message,
    COUNT(*) AS orphaned_records_count
FROM 
    job_postings_fact
WHERE 
    company_id NOT IN (SELECT company_id FROM company_dim)

UNION ALL

SELECT
    'referential integrity check between `skill_job_dim` and `job_postings_fact`' AS info_message,
    COUNT(*) AS orphaned_records_count
FROM 
    skills_job_dim
WHERE 
    job_id NOT IN (SELECT job_id FROM job_postings_fact)
    
UNION ALL

SELECT
    'referential integrity check between `skill_job_dim` and `skills_dim`' AS info_message,
    COUNT(*) AS orphaned_records_count
FROM 
    skills_job_dim
WHERE 
    skill_id NOT IN (SELECT skill_id FROM skills_dim);


-- sample data
SELECT '=== company_dim ===' AS table_name;
SELECT * FROM company_dim LIMIT 5;

SELECT '=== skills_dim ===' AS table_name;
SELECT * FROM skills_dim LIMIT 5;

SELECT '=== job_postings_fact ===' AS table_name;
SELECT * FROM job_postings_fact LIMIT 5;

SELECT '=== skills_job_dim ===' AS table_name;
SELECT * FROM skills_job_dim LIMIT 5;