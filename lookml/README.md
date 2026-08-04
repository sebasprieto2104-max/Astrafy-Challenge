# LookML Semantic Layer

Structurally ready to deploy as a Looker project: connect a BigQuery
connection named `astrafy_bigquery` (see `model.lkml`), set the two
constants in that file to your real GCP project/dataset, and point Looker
at this `lookml/` folder as the project root.

```
lookml/
├── manifest.lkml                          # Looker project declaration
├── model.lkml                             # connection, constants, explores
└── views/
    ├── orders_common.view.lkml            # shared dims/measures (extension: required)
    ├── fct_orders.view.lkml                # -> dbt marts.fct_orders        (Ex. 4)
    └── fct_orders_segmented_2026.view.lkml # -> dbt marts.fct_orders_segmented_2026 (Ex. 6)
```

## Design decisions

- **1:1 mapping to dbt marts, zero re-derived logic.** Every dimension and
  measure here reads a column that already exists, tested and documented,
  in a dbt mart. Segmentation in particular is not recomputed with a
  `CASE` statement in LookML — it's read directly from
  `order_segmentation`, whose only source of truth is the dbt macro
  `get_order_segment()`. If the business rule changes, it changes once,
  in dbt, and every Looker explore picks it up automatically.

- **DRY via view extension.** `orders_common.view.lkml` holds every field
  shared by both fact views (order_id, order_date, net_sales,
  qty_product, and their derived measures). Both `fct_orders` and
  `fct_orders_segmented_2026` extend it and only add what's unique to
  them.

- **Conversational Analytics (GenAI) readiness:**
  - Every dimension/measure has a plain-language `description`, not just
    a technical label.
  - Technical identifiers (`order_id`, `customer_id`) are `hidden: yes`,
    so they don't appear as candidate fields for a natural-language
    query, while remaining available for joins and drill-through.
  - `order_segmentation` has a `suggestions:` list, and its description
    spells out the exact business rule for each value.
  - Explicit per-segment measures (`count_vip`, `revenue_vip`, etc.)
    exist precisely so an AI doesn't have to correctly construct a
    filtered aggregation on the fly for the most common question
    pattern.
  - Each explore has a description stating exactly what data it covers
    and what it does not cover (e.g. `fct_orders_segmented_2026`
    explicitly says it's 2026-only).

- **`persist_with` + a `datagroup` triggered off `MAX(order_date)`** so
  Looker's PDT/query cache invalidates automatically the day dbt loads
  new data, instead of serving stale numbers or over-querying BigQuery.