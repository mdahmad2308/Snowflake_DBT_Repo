{{
    config(
        materialized='table', alias='DIM_CUST', database='SCD_DB', schema='public'
    )
}}

select * 
from {{ source('raw_source', 'DIM_CUSTOMER') }}