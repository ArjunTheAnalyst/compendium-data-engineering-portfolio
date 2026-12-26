-- 03_populate_skills_dim

-- skills_dim
SELECT 'loading skills_dim' AS info_message;

INSERT INTO skills_dim (
    skill_id,
    skills
)

WITH distinct_skills AS
(SELECT DISTINCT
-- Strip brackets and quotes, split on commas, explode into rows, and trim spaces
    TRIM(UNNEST(STRING_SPLIT(REPLACE(REPLACE(REPLACE(job_skills, '[', ''), ']', ''), '''', ''), ','))) AS skills
FROM
    job_postings)

SELECT
    ROW_NUMBER() OVER(ORDER BY skills) AS skill_id,
    skills
FROM
    distinct_skills
WHERE
    skills IS NOT NULL;


-- verify row counts
SELECT
    'skills_dim' AS table_name,
    COUNT(*) AS records_count
FROM
    skills_dim;


-- sample data
SELECT '=== skills_dim ===' AS table_name;
SELECT * FROM skills_dim LIMIT 5;