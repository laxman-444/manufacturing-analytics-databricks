SELECT COUNT(*) FROM manufacturing.default.silver_machines;

SELECT COUNT(*) FROM manufacturing.default.silver_production;

SELECT COUNT(*) FROM manufacturing.default.silver_quality_inspections;

SELECT COUNT(*) FROM manufacturing.default.silver_machine_downtime;

SELECT * FROM manufacturing.default.silver_machines_rejected;

SELECT * FROM manufacturing.default.silver_production_rejected;

SELECT * FROM manufacturing.default.silver_quality_inspections_rejected;

SELECT * FROM manufacturing.default.silver_machine_downtime_rejected;

SELECT
    validation_reason,
    COUNT(*) AS rejected_records
FROM manufacturing.default.silver_production_rejected
GROUP BY validation_reason
ORDER BY rejected_records DESC;

SELECT
    (SELECT COUNT(*) FROM manufacturing.default.bronze_production)
        AS bronze_records,
    (SELECT COUNT(*) FROM manufacturing.default.silver_production)
        AS valid_records,
    (SELECT COUNT(*) FROM manufacturing.default.silver_production_rejected)
        AS rejected_records;

-- Expected: bronze_records = valid_records + rejected_records
