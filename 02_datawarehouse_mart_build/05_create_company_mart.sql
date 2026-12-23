-- 05_create_company_mart

DROP SCHEMA IF EXISTS company_mart CASCADE;

CREATE SCHEMA company_mart;

-- dim_job_title_short
CREATE TABLE company_mart.dim_job_title_short (
    job_title_short_id      INTEGER     PRIMARY KEY,
    job_title_short         VARCHAR
);

SELECT '=== loading dim_job_title_short ===' AS info_message;

INSERT INTO company_mart.dim_job_title_short (
    job_title_short_id,
    job_title_short
)

WITH distinct_job_title_shorts AS
(SELECT DISTINCT
    job_title_short
FROM
    job_postings_fact
WHERE
-- exclude NULL `job_title_short`s used to derive `job_title_short_id`
    job_title_short IS NOT NULL)

SELECT
    ROW_NUMBER() OVER(ORDER BY job_title_short) AS job_title_short_id,
    job_title_short
FROM
    distinct_job_title_shorts;


-- dim_job_title
CREATE TABLE company_mart.dim_job_title (
    job_title_id      INTEGER     PRIMARY KEY,
    job_title         VARCHAR
);

SELECT '=== loading dim_job_title ===' AS info_message;

INSERT INTO company_mart.dim_job_title (
    job_title_id,
    job_title
)

WITH distinct_job_titles AS
(SELECT DISTINCT
    job_title
FROM
    job_postings_fact
WHERE
-- exclude NULL `job_title`s used to derive `job_title_id`
    job_title IS NOT NULL)

SELECT
    ROW_NUMBER() OVER(ORDER BY job_title) AS job_title_id,
    job_title
FROM
    distinct_job_titles;


-- dim_company
CREATE TABLE company_mart.dim_company (
    company_id      INTEGER     PRIMARY KEY,
    company_name    VARCHAR
);

SELECT '=== loading dim_company ===' AS info_message;

INSERT INTO company_mart.dim_company (
    company_id,
    company_name   
)

SELECT
    company_id,
    company_name
FROM
    company_dim;