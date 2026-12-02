CREATE CATALOG IF NOT EXISTS manufacturing;

CREATE SCHEMA IF NOT EXISTS manufacturing.default;

CREATE SCHEMA IF NOT EXISTS manufacturing.manufacturing_schema;

CREATE VOLUME IF NOT EXISTS
manufacturing.manufacturing_schema.landing;
