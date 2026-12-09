{{ config(
    materialized='incremental',
    incremental_strategy='merge',
    unique_key='transaction_id',
    partition_by={'field': 'txn_date', 'data_type': 'date'},
    cluster_by=['transaction_id'],
    incremental_predicates=[
        "DBT_INTERNAL_DEST.txn_date >= date_sub(date('" ~ var('batch_date') ~ "'), interval " ~ var('lookback_days') ~ " day)"
    ]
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
{% if is_incremental() %}
qualify row_number() over (partition by transaction_id order by updated_at desc) = 1
{% endif %}