-- PROYECTO FINAL DE BASES DE DATOS
-- Accidentes vehiculares en Nueva York, 2024
-- Análisis exploratorio de datos originales


-- 1. DIMENSIONES DEL CONJUNTO DE DATOS

SELECT COUNT(*) AS total_registros
FROM staging.choques_raw;

SELECT COUNT(*) AS total_atributos
FROM information_schema.columns
WHERE table_schema = 'staging'
  AND table_name = 'choques_raw';


-- 2. IDENTIFICACIÓN DE VALORES ÚNICOS
-- Se evalúan las 29 columnas originales.

SELECT
    atributo,
    COUNT(*) AS total_registros,
    COUNT(DISTINCT valor) AS valores_distintos,
    COUNT(valor) AS valores_no_nulos,
    COUNT(DISTINCT valor) = COUNT(*) AS todos_unicos
FROM staging.choques_raw AS r
CROSS JOIN LATERAL
    jsonb_each_text(to_jsonb(r)) AS j(atributo, valor)
GROUP BY atributo
ORDER BY valores_distintos DESC;


-- 3. RANGO DE FECHAS

SELECT
    MIN(crash_date::DATE) AS fecha_minima,
    MAX(crash_date::DATE) AS fecha_maxima
FROM staging.choques_raw
WHERE pg_input_is_valid(crash_date, 'date');


-- 4. ESTADÍSTICAS DE ATRIBUTOS NUMÉRICOS

SELECT
    atributo,
    MIN(valor::NUMERIC) AS minimo,
    MAX(valor::NUMERIC) AS maximo,
    ROUND(AVG(valor::NUMERIC), 4) AS promedio
FROM staging.choques_raw AS r
CROSS JOIN LATERAL
    jsonb_each_text(to_jsonb(r)) AS j(atributo, valor)
WHERE (
    atributo LIKE 'number_of_%'
    OR atributo IN ('latitude', 'longitude')
)
AND pg_input_is_valid(valor, 'numeric')
GROUP BY atributo
ORDER BY atributo;


-- 5. IDENTIFICADORES DUPLICADOS

SELECT
    collision_id,
    COUNT(*) AS repeticiones
FROM staging.choques_raw
GROUP BY collision_id
HAVING COUNT(*) > 1
ORDER BY repeticiones DESC;


-- 6. REGISTROS COMPLETAMENTE DUPLICADOS

SELECT
    COUNT(*) - COUNT(DISTINCT r)
        AS registros_duplicados
FROM staging.choques_raw AS r;


-- 7. DUPLICADOS Y DISTRIBUCIÓN CATEGÓRICA

-- Accidentes por distrito

SELECT
    borough,
    COUNT(*) AS total_accidentes
FROM staging.choques_raw
GROUP BY borough
ORDER BY total_accidentes DESC;


-- Accidentes por tipo del primer vehículo

SELECT
    vehicle_type_code1,
    COUNT(*) AS frecuencia
FROM staging.choques_raw
GROUP BY vehicle_type_code1
ORDER BY frecuencia DESC;


-- Accidentes por factor contribuyente principal

SELECT
    contributing_factor_vehicle_1,
    COUNT(*) AS frecuencia
FROM staging.choques_raw
GROUP BY contributing_factor_vehicle_1
ORDER BY frecuencia DESC;


-- Variantes de escritura en categorías

SELECT
    UPPER(BTRIM(vehicle_type_code1)) AS categoria,
    COUNT(DISTINCT vehicle_type_code1) AS variantes
FROM staging.choques_raw
WHERE vehicle_type_code1 IS NOT NULL
GROUP BY UPPER(BTRIM(vehicle_type_code1))
HAVING COUNT(DISTINCT vehicle_type_code1) > 1
ORDER BY variantes DESC;


-- 8. VALORES NULOS Y VACÍOS
-- Se evalúan todas las columnas.

SELECT
    atributo,
    COUNT(*) FILTER (
        WHERE valor IS NULL
    ) AS valores_nulos,
    COUNT(*) FILTER (
        WHERE valor IS NOT NULL
        AND valor ~ '^[[:space:]]*$'
    ) AS valores_vacios,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE valor IS NULL
            OR valor ~ '^[[:space:]]*$'
        ) / COUNT(*),
        2
    ) AS porcentaje_faltante
FROM staging.choques_raw AS r
CROSS JOIN LATERAL
    jsonb_each_text(to_jsonb(r)) AS j(atributo, valor)
GROUP BY atributo
ORDER BY porcentaje_faltante DESC;


-- 9. POSIBLE REDUNDANCIA GEOGRÁFICA

SELECT
    COUNT(*) FILTER (
        WHERE latitude IS NOT NULL
        AND longitude IS NOT NULL
    ) AS registros_con_coordenadas,

    COUNT(*) FILTER (
        WHERE location IS NOT NULL
        AND location !~ '^[[:space:]]*$'
    ) AS registros_con_location,

    COUNT(*) FILTER (
        WHERE latitude IS NOT NULL
        AND longitude IS NOT NULL
        AND location IS NOT NULL
        AND location !~ '^[[:space:]]*$'
    ) AS registros_con_ambos

FROM staging.choques_raw;


-- 10. FORMATOS NUMÉRICOS INCORRECTOS

SELECT
    atributo,
    COUNT(*) AS valores_invalidos
FROM staging.choques_raw AS r
CROSS JOIN LATERAL
    jsonb_each_text(to_jsonb(r)) AS j(atributo, valor)
WHERE atributo LIKE 'number_of_%'
  AND valor IS NOT NULL
  AND NOT pg_input_is_valid(valor, 'integer')
GROUP BY atributo;


-- 11. FECHAS Y HORAS INVÁLIDAS

SELECT
    COUNT(*) FILTER (
        WHERE crash_date IS NOT NULL
        AND NOT pg_input_is_valid(crash_date, 'date')
    ) AS fechas_invalidas,

    COUNT(*) FILTER (
        WHERE crash_time IS NOT NULL
        AND NOT pg_input_is_valid(crash_time, 'time')
    ) AS horas_invalidas

FROM staging.choques_raw;


-- 12. IDENTIFICADORES INVÁLIDOS

SELECT COUNT(*) AS identificadores_invalidos
FROM staging.choques_raw
WHERE collision_id IS NULL
   OR NOT pg_input_is_valid(collision_id, 'bigint');

   