{{ config(
    materialized='incremental',
    incremental_strategy='merge',
    unique_key='transaction_id',
    on_schema_change='append_new_columns',
    partition_by={'field': 'txn_date', 'data_type': 'date'},
    cluster_by=['transaction_id']
) }}

{% if is_incremental() %}
  {% set feed = source('naag_mac_raw', 'bank_txn_batch_1') %}
{% else %}
  {% set feed = source('naag_mac_raw', 'bank_transactions') %}
{% endif %}

select
    transaction_id, account_id, txn_date, txn_ts,
    status, amount, updated_at, ingested_at, is_deleted, 'DEMO' as source_system
from {{ feed }}
{% if is_incremental() %}
where txn_ts > (
    select timestamp_sub(max(txn_ts), interval {{ var('late_window_days') }} day)
    from {{ this }}
)
{% endif %}