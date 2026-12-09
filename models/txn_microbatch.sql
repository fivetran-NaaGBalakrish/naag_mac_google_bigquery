{{ config(
    materialized='incremental',
    incremental_strategy='microbatch',
    event_time='txn_ts',
    batch_size='day',
    begin='2026-11-20',
    lookback=10,
    partition_by={'field': 'txn_date', 'data_type': 'date'},
    cluster_by=['transaction_id']
) }}

with feed as (
    select transaction_id, account_id, txn_date, txn_ts,
           status, amount, updated_at, ingested_at, is_deleted
    from {{ source('naag_mac_raw', 'bank_transactions') }}

    {% if var('batch_no', 0) >= 1 %}
    union all
    select transaction_id, account_id, txn_date, txn_ts,
           status, amount, updated_at, ingested_at, is_deleted
    from {{ source('naag_mac_raw', 'bank_txn_batch_1') }}
    {% endif %}
)

select *
from feed
where if(txn_date = date('{{ var("fail_day", "1900-01-01") }}'), error('forced demo failure'), true)
qualify row_number() over (partition by transaction_id order by updated_at desc) = 1