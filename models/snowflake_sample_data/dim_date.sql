{{
    config(
        materialized='table', transient='false'
    )
}}
SELECT
        d_date_sk,
        d_date,
        d_day_name,
        d_month_seq,
        d_week_seq,
        d_year
    FROM {{ source('sample_data', 'date_dim') }}