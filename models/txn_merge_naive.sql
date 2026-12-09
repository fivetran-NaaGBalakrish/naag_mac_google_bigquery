{{ config(
    materialized='incremental',
    incremental_strategy='merge',
    unique_key='transaction_id',
    partition_by={'field': 'txn_date', 'data_type': 'date'}
) }}

{% if is_incremental() %}
  {% set feed = source('naag_mac_raw', 'bank_txn_batch_1') %}
{% else %}
  {% set feed = source('naag_mac_raw', 'bank_transactions') %}
{% endif %}

select
    transaction_id,
    account_id,
    txn_date,
    txn_ts,
    status,
    amount,
    updated_at,
    ingested_at,
    is_deleted
from {{ feed }}