SELECT COUNT(*)
FROM manufacturing.manufacturing_schema.bronze_machines;

SELECT COUNT(*)
FROM manufacturing.manufacturing_schema.bronze_production;

SELECT COUNT(*)
FROM manufacturing.manufacturing_schema.bronze_quality_inspections;

SELECT COUNT(*)
FROM manufacturing.manufacturing_schema.bronze_machine_downtime;

SELECT
    source_file_name,
    ingestion_timestamp,
    COUNT(*) AS total_records
FROM manufacturing.default.bronze_production
GROUP BY
    source_file_name,
    ingestion_timestamp;
