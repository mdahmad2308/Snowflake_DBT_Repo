{{
    config(
        materialized='incremental',
        unique_key='transaction_id',
        incremental_strategy='merge'
    )
}}

select * from {{ source('scd_source', 'transactions') }}

{% if is_incremental() %}
    -- this filter will only be applied on an incremental run
    where updated_dt > (select max(updated_dt) from {{ this }}) 
{% endif %}