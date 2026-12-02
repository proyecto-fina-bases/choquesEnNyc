-- PROYECTO FINAL DE BASES DE DATOS
-- Diagnóstico complementario de inconsistencias


-- 1. Revisar el formato de los identificadores

SELECT
    collision_id,
    LENGTH(collision_id) AS longitud,
    pg_input_is_valid(
        collision_id, 'bigint'
    ) AS bigint_valido,
    pg_input_is_valid(
        collision_id, 'numeric'
    ) AS numeric_valido,
    ENCODE(
        CONVERT_TO(collision_id, 'UTF8'), 'hex'
    ) AS representacion_hexadecimal
FROM staging.choques_raw
LIMIT 10;


-- 2. Revisar el formato de las ubicaciones

SELECT
    collision_id,
    latitude,
    longitude,
    location
FROM staging.choques_raw
WHERE location IS NOT NULL
LIMIT 10;


-- 3. Contar coordenadas iguales a cero

SELECT
    COUNT(*) FILTER (
        WHERE latitude::NUMERIC = 0
    ) AS latitudes_cero,

    COUNT(*) FILTER (
        WHERE longitude::NUMERIC = 0
    ) AS longitudes_cero,

    COUNT(*) FILTER (
        WHERE latitude::NUMERIC = 0
           OR longitude::NUMERIC = 0
    ) AS coordenadas_invalidas

FROM staging.choques_raw;


-- 4. Identificar discrepancias en lesionados

SELECT COUNT(*) AS lesionados_inconsistentes
FROM staging.choques_raw
WHERE number_of_persons_injured::INTEGER
    <>
    number_of_pedestrians_injured::INTEGER
    + number_of_cyclist_injured::INTEGER
    + number_of_motorist_injured::INTEGER;


-- 5. Identificar discrepancias en fallecidos

SELECT COUNT(*) AS fallecidos_inconsistentes
FROM staging.choques_raw
WHERE number_of_persons_killed::INTEGER
    <>
    number_of_pedestrians_killed::INTEGER
    + number_of_cyclist_killed::INTEGER
    + number_of_motorist_killed::INTEGER;


-- 6. Identificar cantidades negativas

SELECT
    atributo,
    COUNT(*) AS valores_negativos
FROM staging.choques_raw AS r
CROSS JOIN LATERAL
    jsonb_each_text(to_jsonb(r)) AS j(atributo, valor)
WHERE atributo LIKE 'number_of_%'
  AND CASE
        WHEN pg_input_is_valid(valor, 'integer')
        THEN valor::INTEGER < 0
        ELSE FALSE
      END
GROUP BY atributo;


-- 7. Analizar correspondencia entre
-- tipos de vehículos y factores contribuyentes

SELECT
    posicion,

    COUNT(*) FILTER (
        WHERE tipo IS NULL
          AND factor IS NOT NULL
    ) AS factor_sin_tipo,

    COUNT(*) FILTER (
        WHERE tipo IS NOT NULL
          AND factor IS NULL
    ) AS tipo_sin_factor,

    COUNT(*) FILTER (
        WHERE tipo IS NOT NULL
          AND factor IS NOT NULL
    ) AS ambos_registrados,

    COUNT(*) FILTER (
        WHERE tipo IS NULL
          AND factor IS NULL
    ) AS ambos_ausentes

FROM staging.choques_raw AS r

CROSS JOIN LATERAL (
    VALUES
        (1, r.vehicle_type_code1,
            r.contributing_factor_vehicle_1),

        (2, r.vehicle_type_code2,
            r.contributing_factor_vehicle_2),

        (3, r.vehicle_type_code_3,
            r.contributing_factor_vehicle_3),

        (4, r.vehicle_type_code_4,
            r.contributing_factor_vehicle_4),

        (5, r.vehicle_type_code_5,
            r.contributing_factor_vehicle_5)

) AS v(posicion, tipo, factor)

GROUP BY posicion
ORDER BY posicion;
