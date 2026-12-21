-- Tables
SELECT  * FROM  job_postings_fact LIMIT 10;
SELECT * FROM skills_job_dim LIMIT 10;
SELECT * FROM skills_dim LIMIT 10;
SELECT * FROM company_dim LIMIT 10;

/*
Question: 
Write an SQL query to identify high-demand skills and their salary trends for remote “Data Engineer” job postings.
*/
SELECT '=== TOP PAID SKILLS ===' AS info_message;

SELECT
    sjd.skill_id,
    sd.skills,
    COUNT(sjd.skill_id) AS skill_count,
    ROUND(MEDIAN(jpf.salary_year_avg), 0) AS median_salary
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
-- AND
--     jpf.salary_year_avg IS NOT NULL
GROUP BY
    sjd.skill_id,
    sd.skills
HAVING
    COUNT(sjd.skill_id) >= 100
ORDER BY
    median_salary DESC
LIMIT 25;

/*
┌──────────┬────────────┬─────────────┬───────────────┐
│ skill_id │   skills   │ skill_count │ median_salary │
│  int32   │  varchar   │    int64    │    double     │
├──────────┼────────────┼─────────────┼───────────────┤
│       32 │ rust       │         232 │      210000.0 │
│       34 │ golang     │         912 │      184000.0 │
│      217 │ terraform  │        3248 │      184000.0 │
│      103 │ spring     │         364 │      175500.0 │
│       64 │ neo4j      │         277 │      170000.0 │
│      112 │ gdpr       │         582 │      169616.0 │
│      253 │ zoom       │         127 │      168438.0 │
│      116 │ graphql    │         445 │      167500.0 │
│       11 │ mongo      │         265 │      162250.0 │
│      140 │ fastapi    │         204 │      157500.0 │
│      145 │ django     │         265 │      155000.0 │
│      224 │ bitbucket  │         478 │      155000.0 │
│        5 │ crystal    │         129 │      154224.0 │
│      211 │ atlassian  │         249 │      151500.0 │
│       27 │ c          │         444 │      151500.0 │
│       30 │ typescript │         388 │      151000.0 │
│      213 │ kubernetes │        4202 │      150500.0 │
│      104 │ airflow    │        9996 │      150000.0 │
│      139 │ ruby       │         368 │      150000.0 │
│       20 │ css        │         262 │      150000.0 │
│       10 │ ruby       │         368 │      150000.0 │
│      150 │ node       │         179 │      150000.0 │
│       61 │ redis      │         605 │      149000.0 │
│      220 │ ansible    │         475 │      148798.0 │
│       82 │ vmware     │         136 │      148798.0 │
└──────────┴────────────┴─────────────┴───────────────┘
*/