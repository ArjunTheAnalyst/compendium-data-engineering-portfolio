-- 04_populate_job_postings_fact

-- fact_table
SELECT 'loading job_postings_fact' AS info_message;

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
    ROW_NUMBER() OVER(ORDER BY jp.job_posted_date) AS job_id,
    cd.company_id,
    jp.job_title_short,
    jp.job_title,
    jp.job_location,
    jp.job_via,
    jp.job_schedule_type,
    jp.job_work_from_home,
    jp.search_location,
    jp.job_posted_date,
    jp.job_no_degree_mention,
    jp.job_health_insurance,
    jp.job_country,
    jp.salary_rate,
    jp.salary_year_avg,
    jp.salary_hour_avg

FROM
    job_postings AS jp
LEFT JOIN
    company_dim AS cd
ON
    jp.company_name = cd.company_name;


-- verify row counts
SELECT
    'job_postings_fact' AS table_name,
    COUNT(*) AS records_count
FROM
    job_postings_fact;


-- sample data
SELECT '=== job_postings_fact ===' AS table_name;
SELECT * FROM job_postings_fact LIMIT 5;