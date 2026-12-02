-- Proyecto final de Bases de Datos
-- Carga inicial del conjunto de datos original

BEGIN;

TRUNCATE TABLE staging.choques_raw;

COPY staging.choques_raw
FROM '/data/choques_2024.csv'
WITH (
    FORMAT CSV,
    HEADER MATCH,
    DELIMITER ',',
    ENCODING 'UTF8'
);

COMMIT;

-- Verificar la cantidad de registros cargados

SELECT COUNT(*) AS total_registros
FROM staging.choques_raw;