# Manufacturing Production & Quality Analytics

End-to-end data engineering project on **Databricks**: four raw CSV files are ingested, cleaned, validated and aggregated into analytics tables using the **Medallion Architecture**, orchestrated with **Databricks Workflows** and reported through an **AI/BI Dashboard**.

**Stack:** Databricks · PySpark · Delta Lake · Lakeflow Spark Declarative Pipelines (SDP) · Auto Loader · Databricks Workflows · AI/BI Dashboard

![Architecture](docs/images/figure_2.png)

## Business problem

A manufacturer keeps machine, production, quality and downtime data in separate files, and teams combine them by hand. Source data can contain missing IDs, duplicates, invalid quantities and dates, defective units greater than inspected units, and invalid downtime. This pipeline makes that preparation repeatable and produces trusted metrics.

## Architecture

```
4 CSV files → Bronze → Silver (Valid + Rejected) → Gold → Lakeflow SDP → Workflows → AI/BI Dashboard
```

| Layer | What happens | Tables |
|---|---|---|
| Bronze | Auto Loader ingests raw CSVs as strings, adds `ingestion_timestamp` and `source_file_name` | `bronze_machines`, `bronze_production`, `bronze_quality_inspections`, `bronze_machine_downtime` |
| Silver | Trim/standardise, cast types, validate rules, split valid vs rejected | `silver_<entity>_validated`, `silver_<entity>`, `silver_<entity>_rejected` |
| Gold | Aggregated tables for reporting | `gold_daily_production`, `gold_machine_performance`, `gold_quality_analysis`, `gold_downtime_analysis` |

## Repository structure

```
├── data/raw/               # Source CSVs (machines, production, quality_inspections, machine_downtime)
├── pipeline/
│   ├── 01_bronze.py        # Auto Loader streaming tables
│   ├── 02_silver.py        # Cleansing, validation, valid/rejected split
│   └── 03_gold.py          # Gold analytics materialized views
├── notebooks/
│   ├── 00_source_profiling.py        # Run before the pipeline
│   └── manufacturing_validation.py   # Post-pipeline row-count check (Workflow task 2)
├── sql/                    # Setup, layer validation/reconciliation, dashboard dataset queries
├── dashboard/              # Place exported AI/BI dashboard (.lvdash.json) here
└── docs/images/            # Architecture diagrams and dashboard screenshots
```

## Source data

| File | Rows | Description |
|---|---|---|
| `machines.csv` | 12 | Machine master (factory, line, type, ideal units/hour) |
| `production.csv` | 1,000 | Production runs per machine, product and shift |
| `quality_inspections.csv` | 1,000 | Inspected / defective / good units per run |
| `machine_downtime.csv` | 1,266 | Downtime events with reason |

Relationships: `machines.machine_id → production.machine_id`, `production.production_id → quality_inspections.production_id`, `production.production_id → machine_downtime.production_id`, `machines.machine_id → machine_downtime.machine_id`.

![Relationships](docs/images/figure_1.png)

## How to run

1. **Create catalog, schemas and volume** – run `sql/00_setup.sql` in a Databricks SQL cell.
2. **Upload the four CSVs** from `data/raw/` to `/Volumes/manufacturing/manufacturing_schema/landing/`.
3. *(Optional)* Run `notebooks/00_source_profiling.py` to profile the files.
4. **Create the pipeline** – Jobs & Pipelines → Create Pipeline → name `Manufacturing Production & Quality Analytics`, language Python, catalog `manufacturing`, schema `default`, add `pipeline/01_bronze.py`, `02_silver.py`, `03_gold.py` as source files, triggered mode, then start it. SDP resolves dependencies between datasets automatically.
5. **Create the workflow** – Jobs & Pipelines → Create Job `manufacturing_analytics_workflow`: Task 1 = pipeline, Task 2 = `notebooks/manufacturing_validation.py` (run only if Task 1 succeeds). Add a schedule after testing.
6. **Build the dashboard** – AI/BI Dashboard with the datasets in `sql/04_dashboard_datasets.sql` (three pages, see below).
7. **Validate** – run `sql/01_…`, `02_…`, `03_…` to check counts and reconciliation.

> Dates are expected as `yyyy-MM-dd` and timestamps as `yyyy-MM-dd HH:mm:ss`. Change the parsing patterns in `02_silver.py` if your files differ.

## Data-quality rules (Silver)

- **Machines:** IDs/names not empty, valid installation date, non-negative capacity, unique `machine_id`
- **Production:** IDs not empty, valid date/timestamps, non-negative quantities and minutes, `production_end > production_start`, unique `production_id`
- **Quality:** `inspected_units > 0`, no negatives, `defective ≤ inspected`, `inspected = defective + good`, unique `inspection_id`
- **Downtime:** valid timestamps, `downtime_end > downtime_start`, non-negative minutes, recognised boolean, unique `downtime_id`

Each failed rule is recorded in `validation_reason`; rejected rows go to the `*_rejected` tables with `rejected_timestamp`.

## Dashboard

Three pages built on the Gold tables.

| Page 1 – Production Overview | Page 2 – Machine Performance | Page 3 – Quality & Downtime |
|---|---|---|
| ![p1](docs/images/dashboard_page1.png) | ![p2](docs/images/dashboard_page2.png) | ![p3](docs/images/dashboard_page3.png) |

### Headline results (full dataset)

| Metric | Value |
|---|---|
| Units produced | 629.93K |
| Ideal units | 716.03K |
| Output vs ideal | 88.0% |
| Production runs | 1,000 |
| Total downtime | 18.1K minutes |
| Defective units | 18.57K |
| Defect rate | 2.95% |

## Business questions answered

Units produced, output vs ideal, top factory, top product category, top machine, highest-downtime machines, overall defect rate, most frequent defect type, products with most defects, major downtime reasons, rejected record count, and Bronze→Silver reconciliation.

## Assumptions

`machine_id`, `production_id`, `inspection_id` and `downtime_id` are unique; files are appended to the landing volume; Power BI can replace the AI/BI Dashboard if required.

## License

MIT
