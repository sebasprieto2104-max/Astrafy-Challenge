# Astrafy Take-Home Challenge — BI / Analytics Engineer

dbt + BigQuery transformation pipeline for the `orders` / `sales` e-commerce
dataset. This README explains the architecture, how to run it, the answers
to Exercises 1-6, and the reasoning behind the main design decisions.

## Project structure

```
models/
├── staging/          # 1:1 with raw sources — rename, cast, no business logic
│   ├── stg_orders.sql
│   └── stg_sales.sql
├── intermediate/      # reusable business logic, not meant to be queried directly
│   ├── int_sales_order_agg.sql          # per-order product aggregation
│   └── int_customer_order_rolling_12m.sql  # segmentation source of truth
└── marts/             # final, business-facing tables
    ├── fct_orders.sql                        # Exercise 4
    ├── fct_orders_segmented_2026.sql         # Exercise 6
    ├── rpt_orders_count_2026.sql             # Exercise 1
    ├── rpt_orders_by_month_2026.sql          # Exercise 2
    └── rpt_avg_products_per_order_by_month_2026.sql  # Exercise 3

macros/get_order_segment.sql   # single definition of the New/Returning/VIP rule
seeds/orders.csv, sales.csv    # the raw data, loadable via `dbt seed`
tests/                         # singular tests (data-quality findings, reconciliation)
```

**Why this layering:** staging isolates the project from source schema
changes; intermediate holds the two pieces of logic reused by more than one
downstream model (product aggregation, segmentation) so they're defined
exactly once; marts are the only layer exposed to BI tools.

## How to run

```bash
dbt deps
dbt seed
dbt run
dbt test
```

## Results (validated against the provided dataset)

| Exercise | Answer |
|---|---|
| 1 — Orders in 2026 | **2,573** |
| 2 — Orders per month 2026 | ranges from 167 (Aug) to 389 (Nov) |
| 3 — Avg distinct products/order per month 2026 | ranges ~6.4 to ~8.6 |
| 4 | `fct_orders`, 3,661 rows (2025 + 2026), `qty_product` populated |
| 5 / 6 — Segment split, 2026 | **New: 1,087 · Returning: 794 · VIP: 692** (sums to 2,573) |

## Assumptions

1. **"Number of products per order" (Ex. 3) = distinct SKUs**, not total
   units. `qty_product` (Ex. 4) is total units (`sum(qty)`). These are
   different business questions, computed separately in `int_sales_order_agg`.
2. **Segmentation window is calendar-month**, via `DATE_SUB(order_date,
   INTERVAL 12 MONTH)` — not a 365-day approximation, which would drift
   across leap years and uneven month lengths.
3. **Same-day orders don't count as "prior" to each other** — the join
   predicate is `b.order_date < a.order_date` (strictly before).
4. **The orphan sales line is kept, not dropped**, in staging — staging
   should be a faithful 1:1 copy of the source. It's surfaced as a
   `warn`-severity singular test instead of silently filtered.

## Data quality found & how it's tested

- `stg_orders` / `stg_sales`: non-null and uniqueness generic tests.
- **Orphan sales line** → `assert_no_orphan_sales_lines.sql` (warn severity —
  known, documented issue, shouldn't fail CI on every run).
- **Revenue reconciliation**: order-level `net_sales` vs. sum of line items
  → `assert_order_net_sales_matches_line_items.sql`. Validated: 0 mismatches.

## Performance & cost design (billions-of-rows scale)

- **`fct_orders` and `fct_orders_segmented_2026` are partitioned by
  `order_date`** (monthly), since most business questions filter by a date
  range — BigQuery prunes to only the relevant partitions.
- **Clustered by `customer_id`** (and additionally `order_segmentation` in
  the segmented mart), since that's the primary join/filter key.
- **`inner join` vs `left join` — a deliberate choice, not arbitrary**:
  `fct_orders` uses `left join` against `int_sales_order_agg` because an
  order should still exist even if, for some reason, it had no matching
  sales lines. `fct_orders_segmented_2026` uses `inner join` against the
  segmentation model because every 2026 order *must* have a computed
  segment — if one were missing, we want it to disappear from the mart
  (a visible bug) rather than silently show up as `null`.
- **The segmentation self-join was chosen over a window `RANGE` frame**:
  BigQuery's window `RANGE` frame only accepts numeric offsets (e.g. a
  fixed 365-day window), which drifts across leap years / uneven month
  lengths. `DATE_SUB(..., INTERVAL 12 MONTH)` gives exact calendar-month
  semantics but is only usable as a join predicate, not inside a window
  frame boundary.
- **DRY**: the New/Returning/VIP thresholds live once, as dbt `vars` in
  `dbt_project.yml`, consumed by the `get_order_segment()` macro.

## Part 2 — LookML

See `lookml/` for the full LookML semantic layer. Built directly on
`fct_orders_segmented_2026` and `fct_orders`, so every dimension/measure
maps 1:1 to a tested, documented dbt column. The project contains a
`model.lkml` (connection, constants, two explores), a `manifest.lkml`
(project declaration), and three views under `lookml/views/`:
`orders_common.view.lkml` (shared base via `extension: required`),
`fct_orders.view.lkml`, and `fct_orders_segmented_2026.view.lkml`.
GenAI-readiness implemented via `hidden: yes` on technical identifiers,
`description` fields with full business context, and explicit per-segment
measures so Conversational Analytics never has to guess filter logic.
## Part 3 — Dashboard design

**Interactive Dashboard (live):**  
https://sebasprieto2104-max.github.io/Astrafy-Challenge/dashboard.html

The dashboard visualizes the marketing KPIs (revenue, orders, AOV, active customers,
daily pulse, monthly trends, segment breakdown) and includes a bonus revenue forecast.
The full design rationale — layout choices, KPI selection, and forecast methodology —
is delivered as a PDF per the submission guidelines.
