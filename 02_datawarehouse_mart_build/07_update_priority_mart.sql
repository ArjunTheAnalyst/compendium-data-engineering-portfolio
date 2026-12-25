-- 07_update_priority_mart
-- execute only after step 6

-- update `priority_lvl` for existing roles
UPDATE priority_mart.priority_roles
SET
priority_lvl =  
    CASE
    WHEN role_name LIKE 'Data Engineer' THEN 4
    WHEN role_name LIKE 'Software Engineer' THEN 6
    END
WHERE
    role_name IN ('Software Engineer', 'Data Engineer');


-- add new roles
INSERT INTO priority_mart.priority_roles (
    role_id,
    role_name,
    priority_lvl
)

VALUES

(4, 'Senior Data Analyst', 2),
(5, 'Data Analyst', 3),
(6, 'Business Analyst', 7),
(7, 'Data Scientist', 5);


-- create a temp table simulating the expected snapshot
CREATE OR REPLACE TEMP TABLE source_priority_jobs_snapshot AS
SELECT
    job_postings_fact.job_id,
    job_postings_fact.job_title_short,
    company_dim.company_name,
    job_postings_fact.job_posted_date,
    job_postings_fact.salary_year_avg,
    priority_mart.priority_roles.priority_lvl,
    CURRENT_TIMESTAMP AS updated_at
FROM
    job_postings_fact
LEFT JOIN
    company_dim
ON
    job_postings_fact.company_id = company_dim.company_id
INNER JOIN
    priority_mart.priority_roles
ON
    job_postings_fact.job_title_short = priority_mart.priority_roles.role_name;


-- merge operations
SELECT '=== upsert `source_priority_jobs_snapshot` into `priority_jobs_snapshot` ===' AS info_message;

MERGE INTO
    priority_mart.priority_jobs_snapshot AS target
USING
    source_priority_jobs_snapshot AS source
ON
    target.job_id = source.job_id

WHEN MATCHED AND target.priority_lvl IS DISTINCT FROM source.priority_lvl THEN
UPDATE
SET
    job_title_short = source.job_title_short,
    company_name = source.company_name,
    job_posted_date = source.job_posted_date,
    salary_year_avg = source.salary_year_avg,
    priority_lvl = source.priority_lvl,
    updated_at = source.updated_at

WHEN NOT MATCHED THEN
INSERT (
    job_id,
    job_title_short,
    company_name,
    job_posted_date,
    salary_year_avg,
    priority_lvl,
    updated_at
)

VALUES (
    source.job_id,
    source.job_title_short,
    source.company_name,
    source.job_posted_date,
    source.salary_year_avg,
    source.priority_lvl,
    source.updated_at
)

WHEN NOT MATCHED BY SOURCE THEN DELETE;
-- unchanged jobs remain as is in the snapshot


-- verify row counts across tables
SELECT
    '=== priority_roles ===' AS table_name,
    COUNT(*) AS records_count
FROM
    priority_mart.priority_roles

UNION ALL

SELECT
    '=== priority_jobs_snapshot ===' AS table_name,
    COUNT(*) AS records_count
FROM
    priority_mart.priority_jobs_snapshot;


-- sample data
SELECT '=== priority_jobs_snapshot ===' AS table_name;
SELECT * FROM priority_mart.priority_jobs_snapshot LIMIT 5;


-- updated snapshot sample
SELECT '=== updated snapshot sample ===' AS info_message;

SELECT DISTINCT
    job_title_short,
    COUNT(job_id) OVER(PARTITION BY job_title_short) AS job_count,
    priority_lvl,
    updated_at
FROM
    priority_mart.priority_jobs_snapshot
ORDER BY
    job_count DESC;