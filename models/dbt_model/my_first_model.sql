{{
    config(
        materialized='table', alias='dbt_information', transient=false, database='SCD_DB', schema='SCD_SCHEMA'
    )
}}

Select current_database() as CDB, current_user() as CUSER, current_account() as CAcc