{% macro block_full_refresh() %}
  {% if flags.FULL_REFRESH %}
   {{ log('Detected a Full Refresh', info=True) }} 
  {% endif %}
{% endmacro %}