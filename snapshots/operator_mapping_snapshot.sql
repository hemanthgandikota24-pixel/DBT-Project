{% snapshot operator_mapping_snapshot %}
  {{
    config(
      target_schema='snapshots',
      target_database='Silver',
      unique_key='customer_id',
      strategy='timestamp',
      updated_at='change_date'
    )
  }}

  select  audit_id,
    customer_id,
    old_operator,
    new_operator,
    change_reason,
    change_date
    from {{ source('source', 'fact_operator_mapping_audit') }}

{% endsnapshot %}