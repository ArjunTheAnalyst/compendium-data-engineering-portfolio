-- Tables
SELECT  * FROM  job_postings_fact LIMIT 10;
SELECT * FROM skills_job_dim LIMIT 10;
SELECT * FROM skills_dim LIMIT 10;
SELECT * FROM company_dim LIMIT 10;

/*
Question: 
Write an SQL query to identify the optimal skills and their salary trends for remote “Data Engineer” job postings.
*/
SELECT '=== OPTIMAL SKILLS ===' AS info_message;

SELECT
    sjd.skill_id,
    sd.skills,
    COUNT(sjd.skill_id) AS skill_count,
    ROUND(LN(COUNT(sjd.skill_id)), 1) AS log_normal_skill_count,
    ROUND(MEDIAN(jpf.salary_year_avg), 1) AS median_salary,
    ROUND(MEDIAN(jpf.salary_year_avg) * LN(COUNT(sjd.skill_id)) / 1_000_000, 2) AS optimal_score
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
AND
    jpf.salary_year_avg IS NOT NULL
GROUP BY
    sjd.skill_id,
    sd.skills
HAVING
    COUNT(sjd.skill_id) >= 100
ORDER BY
    optimal_score DESC
LIMIT 25;

/*
┌──────────┬────────────┬─────────────┬────────────────────────┬───────────────┬───────────────┐
│ skill_id │   skills   │ skill_count │ log_normal_skill_count │ median_salary │ optimal_score │
│  int32   │  varchar   │    int64    │         double         │    double     │    double     │
├──────────┼────────────┼─────────────┼────────────────────────┼───────────────┼───────────────┤
│      217 │ terraform  │         193 │                    5.3 │      184000.0 │          0.97 │
│        1 │ python     │        1133 │                    7.0 │      135000.0 │          0.95 │
│       77 │ aws        │         783 │                    6.7 │      137320.3 │          0.91 │
│        0 │ sql        │        1128 │                    7.0 │      130000.0 │          0.91 │
│      104 │ airflow    │         386 │                    6.0 │      150000.0 │          0.89 │
│       92 │ spark      │         503 │                    6.2 │      140000.0 │          0.87 │
│       73 │ snowflake  │         438 │                    6.1 │      135500.0 │          0.82 │
│       97 │ kafka      │         292 │                    5.7 │      145000.0 │          0.82 │
│       74 │ azure      │         475 │                    6.2 │      128000.0 │          0.79 │
│       12 │ java       │         303 │                    5.7 │      135000.0 │          0.77 │
│        7 │ scala      │         247 │                    5.5 │      137290.5 │          0.76 │
│      215 │ git        │         208 │                    5.3 │      140000.0 │          0.75 │
│      213 │ kubernetes │         147 │                    5.0 │      150500.0 │          0.75 │
│       75 │ databricks │         266 │                    5.6 │      132750.0 │          0.74 │
│       79 │ redshift   │         274 │                    5.6 │      130000.0 │          0.73 │
│       78 │ gcp        │         196 │                    5.3 │      136000.0 │          0.72 │
│      106 │ hadoop     │         198 │                    5.3 │      135000.0 │          0.71 │
│        9 │ nosql      │         193 │                    5.3 │      134415.0 │          0.71 │
│       98 │ pyspark    │         152 │                    5.0 │      140000.0 │           0.7 │
│      214 │ docker     │         144 │                    5.0 │      135000.0 │          0.67 │
│        2 │ r          │         133 │                    4.9 │      134775.0 │          0.66 │
│        3 │ go         │         113 │                    4.7 │      140000.0 │          0.66 │
│       80 │ bigquery   │         123 │                    4.8 │      135000.0 │          0.65 │
│      216 │ github     │         127 │                    4.8 │      135000.0 │          0.65 │
│       58 │ postgresql │         129 │                    4.9 │      122500.0 │           0.6 │
└──────────┴────────────┴─────────────┴────────────────────────┴───────────────┴───────────────┘
*/