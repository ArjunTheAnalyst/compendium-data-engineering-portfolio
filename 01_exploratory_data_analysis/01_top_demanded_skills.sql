-- Tables
SELECT  * FROM  job_postings_fact LIMIT 10;
SELECT * FROM skills_job_dim LIMIT 10;
SELECT * FROM skills_dim LIMIT 10;
SELECT * FROM company_dim LIMIT 10;

/*
Question: 
Write an SQL query to identify the top 10 most in-demand skills for remote “Data Engineer” job postings.
*/
SELECT '=== TOP DEMANDED SKILLS ===' AS info_message;

SELECT
    sjd.skill_id,
    sd.skills,
    COUNT(sjd.skill_id) AS skill_count
FROM
    job_postings_fact AS jpf
INNER JOIN
    skills_job_dim AS sjd
ON
    jpf.job_id = sjd.job_id
INNER JOIN
    skills_dim AS sd
ON
    sjd.skill_id = sd.skill_id
WHERE
    jpf.job_title_short LIKE 'Data Engineer'
AND
    jpf.job_work_from_home = 'true'
GROUP BY
    sjd.skill_id,
    sd.skills
ORDER BY
    skill_count DESC
LIMIT 10;

/*
┌──────────┬────────────┬─────────────┐
│ skill_id │   skills   │ skill_count │
│  int32   │  varchar   │    int64    │
├──────────┼────────────┼─────────────┤
│        0 │ sql        │       29221 │
│        1 │ python     │       28776 │
│       77 │ aws        │       17823 │
│       74 │ azure      │       14143 │
│       92 │ spark      │       12799 │
│      104 │ airflow    │        9996 │
│       73 │ snowflake  │        8639 │
│       75 │ databricks │        8183 │
│       12 │ java       │        7267 │
│       78 │ gcp        │        6446 │
└──────────┴────────────┴─────────────┘
*/