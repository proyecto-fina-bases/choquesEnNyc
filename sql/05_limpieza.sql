-- PROYECTO FINAL DE BASES DE DATOS
-- Accidentes vehiculares en Nueva York, 2024
-- Limpieza y transformación de datos


BEGIN;

-- Permite repetir la limpieza durante el desarrollo.
-- La tabla original permanece intacta.

DROP TABLE IF EXISTS staging.choques_limpios;

CREATE TABLE staging.choques_limpios AS

WITH datos_tipados AS (

    SELECT
        r.*,

        CASE
            WHEN pg_input_is_valid(latitude, 'numeric')
            THEN latitude::NUMERIC
        END AS latitud_numerica,

        CASE
            WHEN pg_input_is_valid(longitude, 'numeric')
            THEN longitude::NUMERIC
        END AS longitud_numerica

    FROM staging.choques_raw AS r
)

SELECT

    -- Identificador original

    collision_id,

    -- Información temporal

    crash_date::DATE AS crash_date,
    crash_time::TIME AS crash_time,

    -- Información geográfica

    NULLIF(UPPER(BTRIM(borough)), '') AS borough,

    NULLIF(BTRIM(zip_code), '') AS zip_code,

    CASE
        WHEN latitud_numerica BETWEEN -90 AND 90
         AND longitud_numerica BETWEEN -180 AND 180
         AND latitud_numerica <> 0
         AND longitud_numerica <> 0
        THEN latitud_numerica
        ELSE NULL
    END AS latitude,

    CASE
        WHEN latitud_numerica BETWEEN -90 AND 90
         AND longitud_numerica BETWEEN -180 AND 180
         AND latitud_numerica <> 0
         AND longitud_numerica <> 0
        THEN longitud_numerica
        ELSE NULL
    END AS longitude,

    -- Se conserva temporalmente para evaluar redundancia

    location,

    NULLIF(UPPER(BTRIM(on_street_name)), '')
        AS on_street_name,

    NULLIF(UPPER(BTRIM(off_street_name)), '')
        AS off_street_name,

    NULLIF(UPPER(BTRIM(cross_street_name)), '')
        AS cross_street_name,

    -- Cantidades de víctimas

    number_of_persons_injured::INTEGER
        AS number_of_persons_injured,

    number_of_persons_killed::INTEGER
        AS number_of_persons_killed,

    number_of_pedestrians_injured::INTEGER
        AS number_of_pedestrians_injured,

    number_of_pedestrians_killed::INTEGER
        AS number_of_pedestrians_killed,

    number_of_cyclist_injured::INTEGER
        AS number_of_cyclist_injured,

    number_of_cyclist_killed::INTEGER
        AS number_of_cyclist_killed,

    number_of_motorist_injured::INTEGER
        AS number_of_motorist_injured,

    number_of_motorist_killed::INTEGER
        AS number_of_motorist_killed,

    -- Estandarización de factores contribuyentes

    NULLIF(UPPER(BTRIM(contributing_factor_vehicle_1)), '')
        AS contributing_factor_vehicle_1,

    NULLIF(UPPER(BTRIM(contributing_factor_vehicle_2)), '')
        AS contributing_factor_vehicle_2,

    NULLIF(UPPER(BTRIM(contributing_factor_vehicle_3)), '')
        AS contributing_factor_vehicle_3,

    NULLIF(UPPER(BTRIM(contributing_factor_vehicle_4)), '')
        AS contributing_factor_vehicle_4,

    NULLIF(UPPER(BTRIM(contributing_factor_vehicle_5)), '')
        AS contributing_factor_vehicle_5,

    -- Estandarización de tipos de vehículos

    NULLIF(UPPER(BTRIM(vehicle_type_code1)), '')
        AS vehicle_type_code1,

    NULLIF(UPPER(BTRIM(vehicle_type_code2)), '')
        AS vehicle_type_code2,

    NULLIF(UPPER(BTRIM(vehicle_type_code_3)), '')
        AS vehicle_type_code_3,

    NULLIF(UPPER(BTRIM(vehicle_type_code_4)), '')
        AS vehicle_type_code_4,

    NULLIF(UPPER(BTRIM(vehicle_type_code_5)), '')
        AS vehicle_type_code_5

FROM datos_tipados;

COMMIT;


-- ==========================================
-- VERIFICACIÓN DE LOS RESULTADOS
-- ==========================================


-- 1. Comparación de cantidades de registros

SELECT
    (SELECT COUNT(*)
     FROM staging.choques_raw) AS registros_originales,

    (SELECT COUNT(*)
     FROM staging.choques_limpios) AS registros_limpios;


-- 2. Validación de identificadores

SELECT
    COUNT(*) AS total_identificadores,

    COUNT(DISTINCT collision_id)
        AS identificadores_unicos,

    COUNT(*) FILTER (
        WHERE collision_id !~ '^[0-9a-fA-F]{32}$'
    ) AS formato_hexadecimal_distinto

FROM staging.choques_limpios;


-- 3. Verificar coordenadas corregidas

SELECT COUNT(*) AS coordenadas_corregidas

FROM staging.choques_raw AS r

JOIN staging.choques_limpios AS l
    ON r.collision_id = l.collision_id

WHERE r.latitude IS NOT NULL
  AND r.longitude IS NOT NULL
  AND l.latitude IS NULL
  AND l.longitude IS NULL;


-- 4. Verificar coordenadas iguales a cero

SELECT COUNT(*) AS coordenadas_cero_restantes
FROM staging.choques_limpios
WHERE latitude = 0 OR longitude = 0;


-- 5. Comparación de categorías antes y después

SELECT
    (SELECT COUNT(DISTINCT vehicle_type_code1)
     FROM staging.choques_raw)
        AS categorias_originales,

    (SELECT COUNT(DISTINCT vehicle_type_code1)
     FROM staging.choques_limpios)
        AS categorias_limpias;


-- 6. Comprobar redundancia de location
-- Se extraen las coordenadas contenidas entre paréntesis.

WITH ubicaciones AS (

    SELECT
        latitude,
        longitude,

        REGEXP_MATCH(
            location,
            '[(]([-+]?[0-9]+[.]?[0-9]*),[[:space:]]*([-+]?[0-9]+[.]?[0-9]*)[)]'
        ) AS coordenadas

    FROM staging.choques_raw
    WHERE location IS NOT NULL

)

SELECT

    COUNT(*) AS ubicaciones_analizadas,

    COUNT(*) FILTER (
        WHERE coordenadas IS NULL
    ) AS ubicaciones_no_interpretables,

    COUNT(*) FILTER (
        WHERE coordenadas[1]::NUMERIC =
              CASE
                  WHEN pg_input_is_valid(latitude, 'numeric')
                  THEN latitude::NUMERIC
              END

          AND coordenadas[2]::NUMERIC =
              CASE
                  WHEN pg_input_is_valid(longitude, 'numeric')
                  THEN longitude::NUMERIC
              END
    ) AS ubicaciones_coincidentes

FROM ubicaciones;


-- 7. Registrar inconsistencias de víctimas

SELECT

    COUNT(*) FILTER (
        WHERE number_of_persons_injured <>
              number_of_pedestrians_injured
              + number_of_cyclist_injured
              + number_of_motorist_injured
    ) AS lesionados_inconsistentes,

    COUNT(*) FILTER (
        WHERE number_of_persons_killed <>
              number_of_pedestrians_killed
              + number_of_cyclist_killed
              + number_of_motorist_killed
    ) AS fallecidos_inconsistentes

FROM staging.choques_limpios;


-- 8. Verificar los tipos de datos finales

SELECT
    column_name,
    data_type
FROM information_schema.columns
WHERE table_schema = 'staging'
  AND table_name = 'choques_limpios'
ORDER BY ordinal_position;
ty