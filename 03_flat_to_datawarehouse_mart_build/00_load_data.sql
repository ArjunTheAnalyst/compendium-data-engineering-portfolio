-- 00_load_data

-- drop table if it exists; for clean re-runs and idempotency
DROP TABLE IF EXISTS job_postings;


-- job_postings
CREATE TABLE job_postings (
    job_title_short             VARCHAR,
    job_title                   VARCHAR,
    job_location                VARCHAR,
    job_via                     VARCHAR,
    job_schedule_type           VARCHAR,
    job_work_from_home          BOOLEAN,
    search_location             VARCHAR,
    job_posted_date             DATE,
    job_no_degree_mention       BOOLEAN,
    job_health_insurance        BOOLEAN,
    job_country                 VARCHAR,
    salary_rate                 VARCHAR,
    salary_year_avg             DOUBLE,
    salary_hour_avg             DOUBLE,
    company_name                VARCHAR,
    job_type_skills             VARCHAR,
    job_skills                  VARCHAR
);



SELECT '=== loading job_postings ===' AS info_message;

INSERT INTO job_postings (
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
    salary_hour_avg,
    company_name,
    job_type_skills,
    job_skills
)

SELECT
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
    salary_hour_avg,
    company_name,
    job_type_skills,
    job_skills
FROM
    read_csv('https://storage.googleapis.com/sql_de/job_postings_flat.csv', AUTO_DETECT = TRUE, HEADER = TRUE);


-- verify row counts
SELECT
    'job_postings' AS table_name,
    COUNT(*) AS records_count
FROM
    job_postings;


-- audit table structure
SELECT 'table_structure' AS info_message;
DESCRIBE job_postings;