-- 06_create_priority_mart

DROP SCHEMA IF EXISTS priority_mart CASCADE;

CREATE SCHEMA priority_mart;

-- priority_roles
CREATE TABLE priority_mart.priority_roles (
    role_id         INTEGER     PRIMARY KEY,
    role_name       VARCHAR,
    priority_lvl    INTEGER
);

SELECT '=== loading priority_roles ===' AS info_message;

INSERT INTO priority_mart.priority_roles (
    role_id,
    role_name,
    priority_lvl
)

VALUES

(1, 'Data Engineer', 2),
(2, 'Senior Data Engineer', 1),
(3, 'Software Engineer', 3);


-- priority_jobs_snapshot
CREATE TABLE priority_mart.priority_jobs_snapshot (
    job_id              INTEGER     PRIMARY KEY,
    job_title_short     VARCHAR,
    company_name        VARCHAR,
    job_posted_date     DATE,
    salary_year_avg     DOUBLE,
    priority_lvl        INTEGER,
    updated_at          TIMESTAMP   
);

SELECT '=== loading priority_jobs_snapshot ===' AS info_message;

INSERT INTO priority_mart.priority_jobs_snapshot (
    job_id,
    job_title_short,
    company_name,
    job_posted_date,
    salary_year_avg,
    priority_lvl,
    updated_at   
)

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


-- verify row counts
SELECT
    'priority_jobs_snapshot' AS table_name,
    COUNT(*) AS records_count
FROM
    priority_mart.priority_jobs_snapshot;


-- sample data
SELECT '=== priority_jobs_snapshot ===' AS table_name;
SELECT * FROM priority_mart.priority_jobs_snapshot LIMIT 5;


-- snapshot sample
SELECT '=== snapshot sample ===' AS info_message;

SELECT DISTINCT
    job_title_short,
    COUNT(job_id) OVER(PARTITION BY job_title_short) AS job_count,
    priority_lvl,
    updated_at
FROM
    priority_mart.priority_jobs_snapshot
ORDER BY
    job_count DESC;