{{ config(materialized='table') }}

SELECT
    s_store_sk AS store_sk,
    s_store_id AS store_id,
    s_store_name AS store_name,
    s_number_employees,
    s_floor_space,
    s_city AS store_city,
    s_state AS store_state,
    s_zip AS store_zip
FROM {{ source('sample_data', 'store') }}