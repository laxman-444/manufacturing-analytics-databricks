SELECT * FROM manufacturing.default.gold_daily_production;

SELECT * FROM manufacturing.default.gold_machine_performance;

SELECT * FROM manufacturing.default.gold_quality_analysis;

SELECT * FROM manufacturing.default.gold_downtime_analysis;

SELECT
    SUM(units_produced) AS silver_total
FROM manufacturing.default.silver_production;

SELECT
    SUM(total_units_produced) AS gold_total
FROM manufacturing.default.gold_daily_production;

SELECT
    SUM(defective_units) AS silver_defective_units,
    SUM(good_units) AS silver_good_units
FROM manufacturing.default.silver_quality_inspections;

SELECT
    SUM(total_defective_units) AS gold_defective_units,
    SUM(total_good_units) AS gold_good_units
FROM manufacturing.default.gold_quality_analysis;
