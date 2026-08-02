{% macro get_order_segment(prior_orders_column) %}
{#-
    Classifies an order into New / Returning / VIP based on how many orders
    the same customer placed in the segmentation_lookback_months window
    strictly before this order.

    Thresholds are driven by dbt vars (dbt_project.yml) so the business rule
    can be tuned in one place without touching SQL in every model that uses it.
-#}
    case
        when {{ prior_orders_column }} <= {{ var('new_max_prior_orders') }}
            then 'New'
        when {{ prior_orders_column }} <= {{ var('returning_max_prior_orders') }}
            then 'Returning'
        else 'VIP'
    end
{% endmacro %}