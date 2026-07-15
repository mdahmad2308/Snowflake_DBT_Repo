{{
    config(
        materialized='ephemeral'
    )
}}

select * from {{ source('scd_source', 'transactions') }} where payment_method='UPI'