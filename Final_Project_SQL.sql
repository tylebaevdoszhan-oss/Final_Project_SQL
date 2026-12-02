USE final_project;

SELECT
    (SELECT COUNT(*) FROM customer_info) AS customers,
    (SELECT COUNT(*) FROM transactions_info) AS transactions;
    
    SELECT *
FROM final_project.transactions_info
LIMIT 10;

SELECT
    MIN(date_new) AS first_date,
    MAX(date_new) AS last_date,
    COUNT(DISTINCT ID_client) AS unique_clients,
    COUNT(*) AS total_transactions
FROM final_project.transactions_info;

SELECT
    date_new,
    COUNT(*) AS total_operations
FROM final_project.transactions_info
GROUP BY date_new
ORDER BY date_new;

SELECT date_new, Id_check, ID_client, Sum_payment
FROM final_project.transactions_info
LIMIT 5;

WITH checks AS (
    SELECT
        ID_client,
        STR_TO_DATE(date_new, '%d/%m/%Y') AS purchase_date,
        Id_check,
        SUM(Sum_payment) AS check_amount
    FROM transactions_info
    WHERE STR_TO_DATE(date_new, '%d/%m/%Y') >= '2015-06-01'
      AND STR_TO_DATE(date_new, '%d/%m/%Y') < '2016-06-01'
    GROUP BY ID_client, purchase_date, Id_check
)

SELECT
    ID_client,
    COUNT(DISTINCT DATE_FORMAT(purchase_date, '%Y-%m')) AS active_months,
    ROUND(AVG(check_amount), 2) AS avg_check,
    ROUND(SUM(check_amount) / 12, 2) AS avg_monthly_purchases,
    COUNT(*) AS total_operations
FROM checks
GROUP BY ID_client
HAVING active_months = 12
ORDER BY ID_client;

WITH checks AS (
    SELECT
        STR_TO_DATE(date_new, '%d/%m/%Y') AS purchase_date,
        ID_client,
        Id_check,
        SUM(Sum_payment) AS check_amount
    FROM transactions_info
    WHERE STR_TO_DATE(date_new, '%d/%m/%Y') >= '2015-06-01'
      AND STR_TO_DATE(date_new, '%d/%m/%Y') < '2016-06-01'
    GROUP BY purchase_date, ID_client, Id_check
)

SELECT
    DATE_FORMAT(purchase_date, '%Y-%m') AS month,
    ROUND(AVG(check_amount), 2) AS avg_check
FROM checks
GROUP BY month
ORDER BY month;

WITH checks AS (
    SELECT DISTINCT
        STR_TO_DATE(date_new, '%d/%m/%Y') AS purchase_date,
        ID_client,
        Id_check
    FROM transactions_info
    WHERE STR_TO_DATE(date_new, '%d/%m/%Y') >= '2015-06-01'
      AND STR_TO_DATE(date_new, '%d/%m/%Y') < '2016-06-01'
)

SELECT
    DATE_FORMAT(purchase_date, '%Y-%m') AS month,
    COUNT(*) AS total_operations,
    ROUND(
        COUNT(*) / COUNT(DISTINCT ID_client), 2
    ) AS avg_operations
FROM checks
GROUP BY month
ORDER BY month;

WITH monthly_clients AS (
    SELECT
        DATE_FORMAT(
            STR_TO_DATE(date_new, '%d/%m/%Y'),
            '%Y-%m'
        ) AS month,
        COUNT(DISTINCT ID_client) AS active_clients
    FROM transactions_info
    WHERE STR_TO_DATE(date_new, '%d/%m/%Y') >= '2015-06-01'
      AND STR_TO_DATE(date_new, '%d/%m/%Y') < '2016-06-01'
    GROUP BY month
)

SELECT
    month,
    active_clients,
    ROUND(AVG(active_clients) OVER (), 2) AS avg_clients
FROM monthly_clients
ORDER BY month;

WITH checks AS (
    SELECT
        STR_TO_DATE(date_new, '%d/%m/%Y') AS purchase_date,
        ID_client,
        Id_check,
        SUM(Sum_payment) AS check_amount
    FROM transactions_info
    WHERE STR_TO_DATE(date_new, '%d/%m/%Y') >= '2015-06-01'
      AND STR_TO_DATE(date_new, '%d/%m/%Y') < '2016-06-01'
    GROUP BY purchase_date, ID_client, Id_check
),

monthly AS (
    SELECT
        DATE_FORMAT(purchase_date, '%Y-%m') AS month,
        COUNT(*) AS total_operations,
        SUM(check_amount) AS total_amount
    FROM checks
    GROUP BY month
)

SELECT
    month,
    total_operations,
    ROUND(
        total_operations * 100.0 /
        SUM(total_operations) OVER (), 2
    ) AS operations_percent,
    ROUND(total_amount, 2) AS total_amount,
    ROUND(
        total_amount * 100.0 /
        SUM(total_amount) OVER (), 2
    ) AS amount_percent
FROM monthly
ORDER BY month;

WITH monthly_gender AS (
    SELECT
        DATE_FORMAT(
            STR_TO_DATE(t.date_new, '%d/%m/%Y'),
            '%Y-%m'
        ) AS month,
        CASE
            WHEN c.Gender = 'M' THEN 'M'
            WHEN c.Gender = 'F' THEN 'F'
            ELSE 'NA'
        END AS gender,
        COUNT(DISTINCT t.ID_client) AS clients,
        SUM(t.Sum_payment) AS total_amount
    FROM transactions_info t
    LEFT JOIN customer_info c
        ON t.ID_client = c.Id_client
    WHERE STR_TO_DATE(t.date_new, '%d/%m/%Y') >= '2015-06-01'
      AND STR_TO_DATE(t.date_new, '%d/%m/%Y') < '2016-06-01'
    GROUP BY month, gender
)

SELECT
    month,
    gender,
    clients,
    ROUND(
        clients * 100.0 /
        SUM(clients) OVER (PARTITION BY month), 2
    ) AS clients_percent,
    ROUND(total_amount, 2) AS total_amount,
    ROUND(
        total_amount * 100.0 /
        SUM(total_amount) OVER (PARTITION BY month), 2
    ) AS expenses_percent
FROM monthly_gender
ORDER BY month, gender;

WITH checks AS (
    SELECT
        t.ID_client,
        STR_TO_DATE(t.date_new, '%d/%m/%Y') AS purchase_date,
        t.Id_check,
        SUM(t.Sum_payment) AS check_amount
    FROM transactions_info t
    WHERE STR_TO_DATE(t.date_new, '%d/%m/%Y') >= '2015-06-01'
      AND STR_TO_DATE(t.date_new, '%d/%m/%Y') < '2016-06-01'
    GROUP BY t.ID_client, purchase_date, t.Id_check
),

age_data AS (
    SELECT
        t.*,
        CASE
            WHEN c.Age IS NULL
                 OR TRIM(c.Age) IN ('', 'NA')
            THEN 'NA'
            ELSE CONCAT(
                FLOOR(c.Age / 10) * 10,
                '-',
                FLOOR(c.Age / 10) * 10 + 9
            )
        END AS age_group
    FROM checks t
    LEFT JOIN customer_info c
        ON t.ID_client = c.Id_client
)

SELECT
    age_group,
    COUNT(DISTINCT ID_client) AS total_clients,
    COUNT(*) AS total_operations,
    ROUND(SUM(check_amount), 2) AS total_amount
FROM age_data
GROUP BY age_group
ORDER BY age_group = 'NA',
         CAST(age_group AS UNSIGNED);
         
         WITH checks AS (
    SELECT
        ID_client,
        STR_TO_DATE(date_new, '%d/%m/%Y') AS purchase_date,
        Id_check,
        SUM(Sum_payment) AS check_amount
    FROM transactions_info
    WHERE STR_TO_DATE(date_new, '%d/%m/%Y') >= '2015-06-01'
      AND STR_TO_DATE(date_new, '%d/%m/%Y') < '2016-06-01'
    GROUP BY ID_client, purchase_date, Id_check
),

age_data AS (
    SELECT
        t.*,
        CONCAT(
            YEAR(t.purchase_date), '-Q',
            QUARTER(t.purchase_date)
        ) AS quarter,
        CASE
            WHEN c.Age IS NULL
                 OR TRIM(c.Age) IN ('', 'NA')
            THEN 'NA'
            ELSE CONCAT(
                FLOOR(c.Age / 10) * 10,
                '-',
                FLOOR(c.Age / 10) * 10 + 9
            )
        END AS age_group
    FROM checks t
    LEFT JOIN customer_info c
        ON t.ID_client = c.Id_client
),

quarterly AS (
    SELECT
        quarter,
        age_group,
        COUNT(DISTINCT ID_client) AS total_clients,
        COUNT(*) AS total_operations,
        SUM(check_amount) AS total_amount,
        AVG(check_amount) AS avg_check
    FROM age_data
    GROUP BY quarter, age_group
)

SELECT
    quarter,
    age_group,
    total_clients,
    total_operations,
    ROUND(total_amount, 2) AS total_amount,
    ROUND(avg_check, 2) AS avg_check,
    ROUND(total_operations / total_clients, 2)
        AS avg_operations,
    ROUND(total_amount / total_clients, 2)
        AS avg_expenses,
    ROUND(
        total_operations * 100.0 /
        SUM(total_operations) OVER (PARTITION BY quarter), 2
    ) AS operations_percent,
    ROUND(
        total_amount * 100.0 /
        SUM(total_amount) OVER (PARTITION BY quarter), 2
    ) AS amount_percent
FROM quarterly
ORDER BY quarter, age_group;

SELECT
    COUNT(*) AS total_transactions,
    COUNT(DISTINCT ID_client) AS total_clients,
    MIN(STR_TO_DATE(date_new, '%d/%m/%Y')) AS first_date,
    MAX(STR_TO_DATE(date_new, '%d/%m/%Y')) AS last_date
FROM final_project.transactions_info;

SHOW VARIABLES LIKE 'local_infile';

CREATE TABLE IF NOT EXISTS final_project.transactions_full
LIKE final_project.transactions_info;

LOAD DATA LOCAL INFILE
'C:/Users/User/Downloads/transactions_info.xlsx - TRANSACTIONS (1).csv'
INTO TABLE final_project.transactions_full
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;
