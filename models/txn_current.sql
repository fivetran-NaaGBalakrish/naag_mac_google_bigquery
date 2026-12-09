{{ config(materialized='view') }}

select *
from {{ ref('txn_merge_naive') }}
where not is_deleted