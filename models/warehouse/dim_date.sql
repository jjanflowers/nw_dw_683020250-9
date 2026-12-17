with recursive dates(date_value) as (
    select cast('2003-01-01' as date)
    union all
    select date_value + interval 1 day
    from dates
    where date_value < cast('2006-12-31' as date)
)

select
    cast(strftime(date_value, '%Y%m%d') as integer) as date_key,
    date_value as full_date,
    extract(year from date_value) as year,
    extract(month from date_value) as month,
    extract(day from date_value) as day,
    current_timestamp as insertion_timestamp
from dates