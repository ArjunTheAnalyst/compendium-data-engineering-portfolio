-- 02_populate_company_dim

-- company_dim
SELECT 'loading company_dim' AS info_message;

INSERT INTO company_dim (
    company_id,
    company_name
)

WITH distinct_companies AS
(SELECT DISTINCT
    company_name
FROM
    job_postings
WHERE
    company_name IS NOT NULL)

SELECT
    ROW_NUMBER() OVER(ORDER BY company_name) AS company_id,
    company_name
FROM
    distinct_companies;


-- verify row counts
SELECT
    'company_dim' AS table_name,
    COUNT(*) AS records_count
FROM
    company_dim;


-- sample data
SELECT '=== company_dim ===' AS table_name;
SELECT * FROM company_dim LIMIT 5; 