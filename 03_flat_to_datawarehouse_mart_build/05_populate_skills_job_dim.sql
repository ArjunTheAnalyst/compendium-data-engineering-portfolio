-- 05_populate_skills_job_dim

-- bridge_table
SELECT 'loading skills_job_dim' AS info_message;

INSERT INTO skills_job_dim (
    job_id,
    skill_id
)

WITH parsed_skills AS
(SELECT DISTINCT
    jpf.job_id,
    TRIM(skills.UNNEST :: VARCHAR) AS skills
FROM
    job_postings AS jp
INNER JOIN
    job_postings_fact AS jpf
-- match records on `job_title` & `job_posted_date` to retrieve `job_id`
ON
    jp.job_title = jpf.job_title
AND
    jp.job_posted_date = jpf.job_posted_date
CROSS JOIN
    UNNEST(STRING_SPLIT(REPLACE(REPLACE(REPLACE(jp.job_skills, '[', ''), ']', ''), '''', ''), ',')) AS skills
WHERE
    jp.job_skills IS NOT NULL
AND
    jp.job_skills <> '[]'
AND
    skills IS NOT NULL
AND
    LENGTH(TRIM(skills.UNNEST :: VARCHAR)) > 0)

SELECT DISTINCT
    parsed_skills.job_id,
    skills_dim.skill_id
FROM
    parsed_skills
INNER JOIN
    skills_dim
ON
    parsed_skills.skills = skills_dim.skills;


-- verify row counts
SELECT
    'skills_job_dim' AS table_name,
    COUNT(*) AS records_count
FROM
    skills_job_dim;


-- sample data
SELECT '=== skills_job_dim ===' AS table_name;
SELECT * FROM skills_job_dim LIMIT 5;