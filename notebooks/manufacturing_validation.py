tables = [
    "bronze_machines",
    "bronze_production",
    "bronze_quality_inspections",
    "bronze_machine_downtime",
    "silver_machines",
    "silver_production",
    "silver_quality_inspections",
    "silver_machine_downtime",
    "gold_daily_production",
    "gold_machine_performance",
    "gold_quality_analysis",
    "gold_downtime_analysis"
]

for table_name in tables:
    full_table_name = f"manufacturing.default.{table_name}"
    df = spark.table(full_table_name)
    print(
        table_name,
        "Rows:",
        df.count()
    )
