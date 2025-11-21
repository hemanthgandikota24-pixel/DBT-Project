with seed_operator as (

    select 
        operator_id,
        operator_name,
        region
    from {{ ref('dim_operator') }}

),

operator_history as (

    select
        customer_id,
        old_operator,
        new_operator,
        change_date
    from {{ ref('operator_mapping_snapshot') }}

),

latest_operator as (

    select 
        customer_id,
        new_operator as operator_id,
        change_date,
        row_number() over (partition by customer_id order by change_date desc) as rn
    from operator_history

),

final_operator as (

    select
        lo.customer_id,
        lo.operator_id,
        so.operator_name,
        so.region as operator_region,
        lo.change_date as effective_from
    from latest_operator lo
    left join seed_operator so 
        on lo.operator_id = so.operator_id
    where lo.rn = 1

)

select * from final_operator