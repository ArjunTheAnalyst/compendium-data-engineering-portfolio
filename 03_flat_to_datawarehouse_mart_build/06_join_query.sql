-- 06_join_query

SELECT '=== join query ===' AS info_message;

SELECT
    jpf.job_id,
    jpf.job_title,
    cd.company_name,
    sd.skills
FROM
    job_postings_fact AS jpf
INNER JOIN
    company_dim AS cd
ON
    jpf.company_id = cd.company_id
INNER JOIN
    skills_job_dim AS sjd
ON
    jpf.job_id = sjd.job_id
INNER JOIN
    skills_dim AS sd
ON
    sjd.skill_id = sd.skill_id;