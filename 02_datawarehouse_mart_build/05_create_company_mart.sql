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


-- dim_location
CREATE TABLE company_mart.dim_location (
    location_id     INTEGER     PRIMARY KEY,
    job_country     VARCHAR,
    job_location    VARCHAR
);

SELECT '=== loading dim_location ===' AS info_message;

INSERT INTO company_mart.dim_location (
    location_id,
    job_country,
    job_location   
)

WITH distinct_job_locations AS
(SELECT DISTINCT
    job_country,
    job_location
FROM
    job_postings_fact
WHERE
-- exclude NULL `job_country' and NULL `job_location` used to derive `location_id`
    job_country IS NOT NULL
AND
    job_location IS NOT NULL)

SELECT
    ROW_NUMBER() OVER(ORDER BY job_country, job_location) AS location_id,
    job_country,
    job_location
FROM
    distinct_job_locations;


-- dim_date_month
CREATE TABLE company_mart.dim_date_month (
    month_start_date        DATE        PRIMARY KEY,
    year                    INTEGER,
    month                   INTEGER
);

SELECT '=== loading dim_date_month ===' AS info_message;

INSERT INTO company_mart.dim_date_month (
    month_start_date,
    year,
    month
)

SELECT DISTINCT
    DATE_TRUNC('month', job_posted_date) AS month_start_date,
    EXTRACT(YEAR FROM job_posted_date) AS year,
    EXTRACT(MONTH FROM job_posted_date) AS month
FROM
    job_postings_fact
-- exclude NULL `job_posted_date' used to derive `month_start_date`
WHERE
    job_posted_date IS NOT NULL
ORDER BY
    month_start_date;


-- bridge_job_title
CREATE TABLE company_mart.bridge_job_title (
    job_title_short_id      INTEGER,
    job_title_id            INTEGER,
    PRIMARY KEY (job_title_short_id, job_title_id),
    FOREIGN KEY (job_title_short_id)    REFERENCES company_mart.dim_job_title_short(job_title_short_id),
    FOREIGN KEY (job_title_id)          REFERENCES company_mart.dim_job_title(job_title_id)
);

SELECT '=== loading bridge_job_title ===' AS info_message;

INSERT INTO company_mart.bridge_job_title (
    job_title_short_id,
    job_title_id
)

SELECT DISTINCT
    company_mart.dim_job_title_short.job_title_short_id,
    company_mart.dim_job_title.job_title_id
FROM
    job_postings_fact
INNER JOIN
    company_mart.dim_job_title_short
ON
    job_postings_fact.job_title_short = company_mart.dim_job_title_short.job_title_short
INNER JOIN
    company_mart.dim_job_title
ON
    job_postings_fact.job_title = company_mart.dim_job_title.job_title;


-- bridge_company_location
CREATE TABLE company_mart.bridge_company_location (
    company_id      INTEGER,
    location_id     INTEGER,
    PRIMARY KEY (company_id, location_id),
    FOREIGN KEY (company_id)        REFERENCES company_mart.dim_company(company_id),
    FOREIGN KEY (location_id)       REFERENCES company_mart.dim_location(location_id)
);

SELECT '=== loading bridge_company_location ===' AS info_message;

INSERT INTO company_mart.bridge_company_location (
    company_id,
    location_id
)

SELECT DISTINCT
    job_postings_fact.company_id,
    company_mart.dim_location.location_id
FROM
    job_postings_fact
INNER JOIN
    company_mart.dim_location
ON
    job_postings_fact.job_country = company_mart.dim_location.job_country
AND
    job_postings_fact.job_location = company_mart.dim_location.job_location
WHERE
    job_postings_fact.company_id IS NOT NULL;


-- fact_company_hiring_monthly
CREATE TABLE company_mart.fact_company_hiring_monthly (
    company_id                  INTEGER,
    job_title_short_id          INTEGER,
    month_start_date            DATE,
    job_country                 VARCHAR,
    postings_count              INTEGER,
    median_salary_year          DOUBLE,
    min_salary_year             DOUBLE,
    max_salary_year             DOUBLE,
    remote_share                DOUBLE,
    health_insurance_share      DOUBLE,
    no_degree_mention_share     DOUBLE,
    PRIMARY KEY (company_id, job_title_short_id, month_start_date, job_country),
    FOREIGN KEY (company_id)            REFERENCES company_mart.dim_company(company_id),
    FOREIGN KEY (job_title_short_id)    REFERENCES company_mart.dim_job_title_short(job_title_short_id),
    FOREIGN KEY (month_start_date)      REFERENCES company_mart.dim_date_month(month_start_date)
);

SELECT '=== loading fact_company_hiring_monthly ===' AS info_message;

INSERT INTO company_mart.fact_company_hiring_monthly (
    company_id,
    job_title_short_id,
    month_start_date,
    job_country,
    postings_count,
    median_salary_year,
    min_salary_year,
    max_salary_year,
    remote_share,
    health_insurance_share,
    no_degree_mention_share
)

WITH job_postings_prep AS
(SELECT
    job_postings_fact.company_id,
    company_mart.dim_job_title_short.job_title_short_id,
    DATE_TRUNC('month', job_postings_fact.job_posted_date) AS month_start_date,
    job_postings_fact.job_country,
    job_postings_fact.job_id,
    job_postings_fact.salary_year_avg,
    CASE WHEN job_postings_fact.job_work_from_home = 'true' THEN 1 ELSE 0 END AS is_remote,
    CASE WHEN job_postings_fact.job_health_insurance = 'true' THEN 1 ELSE 0 END AS has_health_insurance,
    CASE WHEN job_postings_fact.job_no_degree_mention = 'true' THEN 1 ELSE 0 END AS has_no_degree_mention
FROM
    job_postings_fact
INNER JOIN
    company_mart.dim_job_title_short
ON
    job_postings_fact.job_title_short = company_mart.dim_job_title_short.job_title_short
WHERE
-- exclude NULL `company_id` required by the fact grain
    job_postings_fact.company_id IS NOT NULL
AND
-- exclude NULL `job_posted_date` required by the fact grain
    job_postings_fact.job_posted_date IS NOT NULL
AND
-- exclude NULL `job_country` required by the fact grain
    job_postings_fact.job_country IS NOT NULL)

SELECT
    company_id,
    job_title_short_id,
    month_start_date,
    job_country,
    COUNT(job_id) AS postings_count,
    MEDIAN(salary_year_avg) AS median_salary_year,
    MIN(salary_year_avg) AS min_salary_year,
    MAX(salary_year_avg) AS max_salary_year,
    AVG(is_remote) AS remote_share,
    AVG(has_health_insurance) AS health_insurance_share,
    AVG(has_no_degree_mention) AS no_degree_mention_share
FROM
    job_postings_prep
GROUP BY
    company_id,
    job_title_short_id,
    month_start_date,
    job_country
ORDER BY
    month_start_date;