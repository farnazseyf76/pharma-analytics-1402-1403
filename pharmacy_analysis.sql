--Task 1: Total Sales Volume and Value by Year
select
1402 AS sales_year,
SUM(packages_sold) AS total_sales_volume,
SUM(retail_sales_amount_irr) AS total_sales_value_irr
FROM public.drug_report_imp

UNION all

SELECT
1403 AS sales_year,
SUM(packages_sold) AS total_sales_volume,
SUM(retail_sales_amount_irr) AS total_sales_value_irr
FROM public.drug_rep
ORDER BY sales_year




--task2 : YOY Sales Value Growth
WITH sales_1402 AS (
SELECT SUM(retail_sales_amount_irr) AS total_value
FROM public.drug_report_imp
),
sales_1403 AS (
SELECT SUM(retail_sales_amount_irr) AS total_value
FROM public.drug_rep
)
SELECT
    sales_1402.total_value AS sales_value_1402_irr,
    sales_1403.total_value AS sales_value_1403_irr,
    ROUND(
         (sales_1403.total_value - sales_1402.total_value)
        / NULLIF(sales_1402.total_value, 0),
        2
    ) AS sales_value_growth_pct
FROM sales_1402
CROSS JOIN sales_1403



--task3: YOY Sales Volume Growth
WITH sales_1402 AS (
    SELECT SUM(packages_sold) AS total_volume
    FROM public.drug_report_imp
),
sales_1403 AS (
SELECT SUM(packages_sold) AS total_volume
FROM public.drug_rep
)
SELECT
sales_1402.total_volume AS sales_volume_1402,
sales_1403.total_volume AS sales_volume_1403,
(sales_1403.total_volume - sales_1402.total_volume)::numeric
    / NULLIF(sales_1402.total_volume, 0) AS sales_volume_growth_rate
FROM sales_1402
CROSS JOIN sales_1403



--task4: Top 10 Suppliers by Sales Value
with top_suppliers as (
    select
        btrim(supplier_company) as supplier,
        sum(retail_sales_amount_irr) as sales_value_1403_irr,
        row_number() over (
            order by sum(retail_sales_amount_irr) desc nulls last,
                     btrim(supplier_company)
        ) as supplier_rank
    from public.drug_rep
    where nullif(btrim(supplier_company), '') is not null
    group by btrim(supplier_company)
    order by supplier_rank
    limit 10
),
sales_1402 as (
    select
        btrim(supplier_company) as supplier,
        sum(retail_sales_amount_irr) as sales_value_1402_irr
    from public.drug_report_imp
    where nullif(btrim(supplier_company), '') is not null
    group by btrim(supplier_company)
),
comparison as (
    select
        t.supplier_rank,
        t.supplier,
        case
            when s.supplier is null then 0
            else s.sales_value_1402_irr
        end as sales_value_1402_irr,
        t.sales_value_1403_irr
    from top_suppliers t
    left join sales_1402 s
        on s.supplier = t.supplier
)
select
    supplier_rank,
    supplier,
    sales_value_1402_irr,
    sales_value_1403_irr,
    sales_value_1403_irr - sales_value_1402_irr as sales_value_change_irr
from comparison
order by supplier_rank



--task5 : Sales Volume for the Top 10 Suppliers by Sales Value
with top_suppliers as (
    select
        btrim(supplier_company) as supplier,
        sum(packages_sold) as sales_volume_1403,
        row_number() over (
            order by sum(retail_sales_amount_irr) desc nulls last,
                     btrim(supplier_company)
        ) as supplier_rank
    from public.drug_rep
    where nullif(btrim(supplier_company), '') is not null
    group by btrim(supplier_company)
    order by supplier_rank
    limit 10
),
volume_1402 as (
    select
        btrim(supplier_company) as supplier,
        sum(packages_sold) as sales_volume_1402
    from public.drug_report_imp
    where nullif(btrim(supplier_company), '') is not null
    group by btrim(supplier_company)
),
comparison as (
    select
        top_suppliers.supplier_rank,
        top_suppliers.supplier,
        case
            when volume_1402.supplier is null then 0
            else volume_1402.sales_volume_1402
        end as sales_volume_1402,
        top_suppliers.sales_volume_1403
    from top_suppliers
    left join volume_1402
        on volume_1402.supplier = top_suppliers.supplier
)
select
    supplier_rank,
    supplier,
    sales_volume_1402,
    sales_volume_1403,
    sales_volume_1403 - sales_volume_1402 as sales_volume_change
from comparison
order by supplier_rank



--task6: Top 10 Distributors: Packages Sold
with top_distributors as (
    select
        btrim(company_name) as distributor,
        sum(packages_sold) as sales_volume_1403,
        row_number() over (
            order by sum(packages_sold) desc nulls last,
                     btrim(company_name)
        ) as distributor_rank
    from public.drug_rep
    where nullif(btrim(company_name), '') is not null
    group by btrim(company_name)
    order by distributor_rank
    limit 10
),
volume_1402 as (
    select
        btrim(company_name) as distributor,
        sum(packages_sold) as sales_volume_1402
    from public.drug_report_imp
    where nullif(btrim(company_name), '') is not null
    group by btrim(company_name)
),
comparison as (
    select
        top_distributors.distributor_rank,
        top_distributors.distributor,
        case
            when volume_1402.distributor is null then 0
            else volume_1402.sales_volume_1402
        end as sales_volume_1402,
        top_distributors.sales_volume_1403
    from top_distributors
    left join volume_1402
        on volume_1402.distributor = top_distributors.distributor
)
select
    distributor_rank,
    distributor,
    sales_volume_1402,
    sales_volume_1403,
    sales_volume_1403 - sales_volume_1402 as sales_volume_change
from comparison
order by distributor_rank


--task7: Sales Value of the Top 10 Distributors by Volume
with top_distributors as (
    select
        btrim(company_name) as distributor,
        sum(retail_sales_amount_irr) as sales_value_1403_irr,
        row_number() over (
            order by sum(packages_sold) desc nulls last,
                     btrim(company_name)
        ) as distributor_rank
    from public.drug_rep
    where nullif(btrim(company_name), '') is not null
    group by btrim(company_name)
    order by distributor_rank
    limit 10
),
value_1402 as (
    select
        btrim(company_name) as distributor,
        sum(retail_sales_amount_irr) as sales_value_1402_irr
    from public.drug_report_imp
    where nullif(btrim(company_name), '') is not null
    group by btrim(company_name)
),
comparison as (
    select
        top_distributors.distributor_rank,
        top_distributors.distributor,
        case
            when value_1402.distributor is null then 0
            else value_1402.sales_value_1402_irr
        end as sales_value_1402_irr,
        top_distributors.sales_value_1403_irr
    from top_distributors
    left join value_1402
        on value_1402.distributor = top_distributors.distributor
)
select
    distributor_rank,
    distributor,
    sales_value_1402_irr,
    sales_value_1403_irr,
    sales_value_1403_irr - sales_value_1402_irr as sales_value_change_irr
from comparison
order by distributor_rank



--task8:
-- Packages Sold by ATC Level 1 
--Sales Value by ATC Level 1
with sales as (
    select
        1402 as sales_year,
        left(upper(btrim(atc_code)), 1) as atc_prefix,
        packages_sold,
        retail_sales_amount_irr
    from public.drug_report_imp

    union all

    select
        1403 as sales_year,
        left(upper(btrim(atc_code)), 1) as atc_prefix,
        packages_sold,
        retail_sales_amount_irr
    from public.drug_rep
)
select
    sales_year,
    case
        when atc_prefix in ('A', 'B', 'C', 'D', 'G', 'H', 'J',
                            'L', 'M', 'N', 'P', 'R', 'S', 'V')
            then atc_prefix
        else 'Unclassified'
    end as atc_level_1,
    sum(packages_sold) as total_packages_sold,
    sum(retail_sales_amount_irr) as total_sales_value_irr
from sales
group by sales_year, atc_level_1
order by sales_year, atc_level_1


--task9
with sales as (
select
        '1402'::text as sales_year,
        left(upper(btrim(atc_code)), 1) as atc_prefix,
        packages_sold,
        retail_sales_amount_irr
    from public.drug_report_imp

    union all

    select
        '1403'::text as sales_year,
        left(upper(btrim(atc_code)), 1) as atc_prefix,
        packages_sold,
        retail_sales_amount_irr
    from public.drug_rep
),
sales_by_atc as (
    select
        sales_year,
        case
            when atc_prefix in ('A', 'B', 'C', 'D', 'G', 'H', 'J',
                                'L', 'M', 'N', 'P', 'R', 'S', 'V')
                then atc_prefix
            else 'Unclassified'
        end as atc_level_1,
        sum(packages_sold) as total_packages_sold,
        sum(retail_sales_amount_irr) as total_sales_value_irr
    from sales
    group by sales_year, atc_level_1
)
select
    sales_year,
    atc_level_1,
    total_packages_sold,
    total_sales_value_irr,
    total_packages_sold::numeric
        / nullif(sum(total_packages_sold) over (partition by sales_year), 0)
        as volume_share,
    total_sales_value_irr::numeric
        / nullif(sum(total_sales_value_irr) over (partition by sales_year), 0)
        as value_share
from sales_by_atc
order by sales_year, atc_level_1



--task10: Sales Value and Volume by OTC Status
with sales as (
    select
        '1402'::text as sales_year,
        is_otc,
        packages_sold,
        retail_sales_amount_irr
    from public.drug_report_imp

    union all

    select
        '1403'::text as sales_year,
        is_otc,
        packages_sold,
        retail_sales_amount_irr
    from public.drug_rep
)
select
    sales_year,
    case is_otc
        when 1 then 'OTC'
        when 0 then 'Rx'
        else 'Unknown'
    end as otc_status,
    sum(packages_sold) as total_packages_sold,
    sum(retail_sales_amount_irr) as total_sales_value_irr
from sales
group by sales_year, otc_status
order by otc_status, sales_year