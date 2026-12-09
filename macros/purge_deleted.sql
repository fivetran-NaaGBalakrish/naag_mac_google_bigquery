{% macro purge_deleted(model_name, window_days) %}
  {% set sql %}
    delete from {{ ref(model_name) }}
    where is_deleted
      and txn_date >= date_sub(date('{{ var("batch_date") }}'), interval {{ window_days }} day)
  {% endset %}
  {% do run_query(sql) %}
  {{ log('Purged deleted rows from ' ~ model_name, info=True) }}
{% endmacro %}