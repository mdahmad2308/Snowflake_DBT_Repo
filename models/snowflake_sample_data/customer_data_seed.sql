{{
    config(
        materialized='table', transient='false',
        pre_hook = ["INSERT into customer_seed_control values ('customer_seed','Load_Started',current_timestamp())",
        "INSERT into customer_seed_control values ('customer_seed_data','Load_Initited',current_timestamp())"],
        post_hook ="INSERT into customer_seed_control values ('customer_seed','Load_Ended',current_timestamp())"
    )
}}
select * from {{ ref('customer_seed') }}