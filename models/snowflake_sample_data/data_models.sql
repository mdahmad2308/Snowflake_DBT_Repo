{{ 
    config(
        materialized='table',
        transient=false
    ) 
}}

WITH customer_source AS (
    SELECT
        c_customer_sk,
        c_customer_id,
        c_first_name,
        c_last_name,
        c_email_address,
        c_current_addr_sk,
        c_birth_country,
        c_birth_year
    FROM {{ source('sample_data', 'customer') }}
),

store_sales_source AS (
    SELECT
        ss_customer_sk,
        ss_sold_date_sk,
        ss_ticket_number,
        ss_ext_sales_price,
        ss_ext_list_price,
        ss_ext_discount_amt,
        ss_store_sk,
        ss_quantity
    FROM {{ source('sample_data', 'store_sales') }} limit 1000
),

date_dim AS (
    select * from {{ ref('dim_date') }}
),

store_dim AS (
    select * from {{ ref('dim_store') }}
),

joined_data AS (
    SELECT
        c.c_customer_id,
        c.c_first_name,
        c.c_last_name,
        c.c_email_address,
        c.c_birth_country,

        d.d_date,
        d.d_year,
        d.d_month_seq,
        d.d_day_name,

        s.ss_ticket_number,
        s.ss_ext_sales_price,
        s.ss_ext_list_price,
        s.ss_ext_discount_amt,
        s.ss_quantity,

        st.store_name,
        st.store_city,
        st.store_state
    FROM store_sales_source s
    LEFT JOIN customer_source c
        ON c.c_customer_sk = s.ss_customer_sk
    LEFT JOIN date_dim d
        ON d.d_date_sk = s.ss_sold_date_sk
    LEFT JOIN store_dim st
        ON st.store_sk = s.ss_store_sk
),

aggregated AS (
    SELECT
        c_customer_id,
        c_first_name || ' ' || c_last_name AS customer_name,
        c_email_address,
        c_birth_country,

        store_name,
        store_city,
        store_state,

        d_year,
        d_month_seq,

        COUNT(DISTINCT ss_ticket_number) AS total_transactions,
        SUM(ss_quantity) AS total_units,

        SUM(ss_ext_sales_price) AS total_sales,
        SUM(ss_ext_list_price) AS total_list_price,
        SUM(ss_ext_discount_amt) AS total_discount,

        SUM(ss_ext_list_price - ss_ext_sales_price) AS gross_margin,

        CASE 
            WHEN SUM(ss_ext_sales_price) > 5000 THEN 'Platinum'
            WHEN SUM(ss_ext_sales_price) BETWEEN 2000 AND 5000 THEN 'Gold'
            WHEN SUM(ss_ext_sales_price) BETWEEN 500 AND 1999 THEN 'Silver'
            ELSE 'Bronze'
        END AS spend_category
    FROM joined_data
    GROUP BY
        c_customer_id, c_first_name, c_last_name, c_email_address, 
        c_birth_country, store_name, store_city, store_state,
        d_year, d_month_seq
),

final AS (
    SELECT
        *,
        RANK() OVER (
            PARTITION BY d_year 
            ORDER BY total_sales DESC
        ) AS yearly_sales_rank,

        SUM(total_sales) OVER (
            PARTITION BY c_customer_id
            ORDER BY d_month_seq
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ) AS rolling_3_month_sales
    FROM aggregated
)

SELECT * FROM final

