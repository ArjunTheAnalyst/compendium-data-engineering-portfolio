-- 04_create_skills_mart

DROP SCHEMA IF EXISTS skills_mart CASCADE;

CREATE SCHEMA skills_mart;

-- dim_skills
CREATE TABLE skills_mart.dim_skills (
    skill_id        INTEGER         PRIMARY KEY,
    skills          VARCHAR,
    skill_type      VARCHAR
);

SELECT '=== loading dim_skills ===' AS info_message;

INSERT INTO skills_mart.dim_skills (
    skill_id,
    skills,
    skill_type
)

SELECT
    skill_id,
    skills,
    skill_type
FROM
    skills_dim;


-- dim_date_month
CREATE TABLE skills_mart.dim_date_month (
    month_start_date    DATE        PRIMARY KEY,
    year                INTEGER,
    month               INTEGER,
    quarter             INTEGER,
    quarter_name        VARCHAR,
    year_quarter        VARCHAR
);

SELECT '=== loading dim_date_month ===' AS info_message;

INSERT INTO skills_mart.dim_date_month (
    month_start_date,
    year,
    month,
    quarter,
    quarter_name,
    year_quarter
)

SELECT DISTINCT
    DATE_TRUNC('month', job_posted_date) AS month_start_date,
    EXTRACT(YEAR FROM job_posted_date) AS year,
    EXTRACT(MONTH FROM job_posted_date) AS month,
    EXTRACT(QUARTER FROM job_posted_date) AS quarter,
    'Q' || EXTRACT(QUARTER FROM job_posted_date) :: VARCHAR AS quarter_name,
    EXTRACT(YEAR FROM job_posted_date) :: VARCHAR || '-Q' || EXTRACT(QUARTER FROM job_posted_date) :: VARCHAR AS year_quarter
FROM
    job_postings_fact
-- exclude NULL dates used to derive `month_start_date`
WHERE
    job_posted_date IS NOT NULL
ORDER BY
    month_start_date;


-- fact_skill_demand_monthly
CREATE TABLE skills_mart.fact_skill_demand_monthly (
    skill_id                            INTEGER,
    month_start_date                    DATE,
    job_title_short                     VARCHAR,
    postings_count                      INTEGER,
    remote_postings_count               INTEGER,
    health_insurance_postings_count     INTEGER,
    no_degree_postings_count            INTEGER,
    PRIMARY KEY (skill_id, month_start_date, job_title_short),
    FOREIGN KEY (skill_id)            REFERENCES skills_mart.dim_skills(skill_id),
    FOREIGN KEY (month_start_date)    REFERENCES skills_mart.dim_date_month(month_start_date)
);

SELECT '=== loading fact_skill_demand_monthly ===' AS info_message;

INSERT INTO skills_mart.fact_skill_demand_monthly (
    skill_id,
    month_start_date,
    job_title_short,
    postings_count,
    remote_postings_count,
    health_insurance_postings_count,
    no_degree_postings_count
)

SELECT
-- `skill_id` is a primary key in `skills_job_dim`; hence, a NULL check is not required
    sjd.skill_id,
    DATE_TRUNC('month', jpf.job_posted_date) AS month_start_date,
    jpf.job_title_short,
    COUNT(jpf.job_id) AS postings_count,
    COUNT(CASE WHEN jpf.job_work_from_home = 'true' THEN 1 ELSE NULL END) AS remote_postings_count,
    COUNT(CASE WHEN jpf.job_health_insurance = 'true' THEN 1 ELSE NULL END) AS health_insurance_postings_count,
    COUNT(CASE WHEN jpf.job_no_degree_mention = 'true' THEN 1 ELSE NULL END) AS no_degree_postings_count
FROM
    job_postings_fact AS jpf
INNER JOIN
    skills_job_dim AS sjd
ON
    jpf.job_id = sjd.job_id
WHERE
-- exclude NULL dates used to derive `month_start_date`
    jpf.job_posted_date IS NOT NULL
AND
-- exclude NULL job_titles required by the fact grain
    jpf.job_title_short IS NOT NULL
GROUP BY
    ALL;


-- verify row counts across tables
SELECT
    'dim_skills' AS table_name,
    COUNT(*) AS records_count
FROM
    skills_mart.dim_skills

UNION ALL

SELECT
    'dim_date_month' AS table_name,
    COUNT(*) AS records_count
FROM
    skills_mart.dim_date_month

UNION ALL

SELECT
    'fact_skill_demand_monthly' AS table_name,
    COUNT(*) AS records_count
FROM
    skills_mart.fact_skill_demand_monthly;


-- referential integrity checks across tables
SELECT
    'referential integrity check between `fact_skill_demand_monthly` and `dim_skills`' AS info_message,
    COUNT(*) AS orphaned_records_count
FROM
    skills_mart.fact_skill_demand_monthly
WHERE
    skill_id NOT IN (SELECT skill_id FROM skills_mart.dim_skills)

UNION ALL

SELECT
    'referential integrity check between `fact_skill_demand_monthly` and `dim_date_month`' AS info_message,
    COUNT(*) AS orphaned_records_count
FROM
    skills_mart.fact_skill_demand_monthly
WHERE
    month_start_date NOT IN (SELECT month_start_date FROM skills_mart.dim_date_month);


-- sample data
SELECT 'dim_skills' AS table_name;
SELECT * FROM skills_mart.dim_skills LIMIT 5;

SELECT 'dim_date_month' AS table_name;
SELECT * FROM skills_mart.dim_date_month LIMIT 5;
 
SELECT 'fact_skill_demand_monthly' AS table_name;
SELECT * FROM skills_mart.fact_skill_demand_monthly LIMIT 5;