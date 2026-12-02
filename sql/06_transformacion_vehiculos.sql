-- PROYECTO FINAL DE BASES DE DATOS
-- Transformación de grupos repetidos de vehículos
-- Preparación para la normalización


BEGIN;

DROP TABLE IF EXISTS staging.vehiculos_limpios;

CREATE TABLE staging.vehiculos_limpios AS

SELECT
    c.collision_id,
    v.posicion,
    v.tipo_vehiculo,
    v.factor_contribuyente

FROM staging.choques_limpios AS c

CROSS JOIN LATERAL (

    VALUES

        (
            1,
            c.vehicle_type_code1,
            c.contributing_factor_vehicle_1
        ),

        (
            2,
            c.vehicle_type_code2,
            c.contributing_factor_vehicle_2
        ),

        (
            3,
            c.vehicle_type_code_3,
            c.contributing_factor_vehicle_3
        ),

        (
            4,
            c.vehicle_type_code_4,
            c.contributing_factor_vehicle_4
        ),

        (
            5,
            c.vehicle_type_code_5,
            c.contributing_factor_vehicle_5
        )

) AS v(
    posicion,
    tipo_vehiculo,
    factor_contribuyente
)

WHERE v.tipo_vehiculo IS NOT NULL
   OR v.factor_contribuyente IS NOT NULL;


ALTER TABLE staging.vehiculos_limpios
ADD PRIMARY KEY (collision_id, posicion);

COMMIT;


-- ==========================================
-- VERIFICACIONES
-- ==========================================


-- 1. Total de posiciones de vehículos registradas

SELECT COUNT(*) AS total_vehiculos_registrados
FROM staging.vehiculos_limpios;


-- 2. Número de accidentes representados

SELECT COUNT(DISTINCT collision_id)
    AS accidentes_con_vehiculos
FROM staging.vehiculos_limpios;


-- 3. Cantidad de tipos de vehículos distintos

SELECT COUNT(DISTINCT tipo_vehiculo)
    AS tipos_distintos
FROM staging.vehiculos_limpios;


-- 4. Cantidad de factores distintos

SELECT COUNT(DISTINCT factor_contribuyente)
    AS factores_distintos
FROM staging.vehiculos_limpios;


-- 5. Distribución por posición

SELECT
    posicion,
    COUNT(*) AS registros
FROM staging.vehiculos_limpios
GROUP BY posicion
ORDER BY posicion;


-- 6. Verificar valores faltantes

SELECT

    COUNT(*) FILTER (
        WHERE tipo_vehiculo IS NULL
    ) AS sin_tipo,

    COUNT(*) FILTER (
        WHERE factor_contribuyente IS NULL
    ) AS sin_factor,

    COUNT(*) FILTER (
        WHERE tipo_vehiculo IS NULL
          AND factor_contribuyente IS NULL
    ) AS ambos_nulos

FROM staging.vehiculos_limpios;


-- 7. Accidentes según número de posiciones registradas

WITH cantidades AS (

    SELECT
        c.collision_id,
        COUNT(v.posicion) AS cantidad

    FROM staging.choques_limpios AS c

    LEFT JOIN staging.vehiculos_limpios AS v
        ON c.collision_id = v.collision_id

    GROUP BY c.collision_id

)

SELECT
    cantidad AS vehiculos_registrados,
    COUNT(*) AS total_accidentes
FROM cantidades
GROUP BY cantidad
ORDER BY cantidad;


-- 8. Muestra de los registros transformados

SELECT *
FROM staging.vehiculos_limpios
ORDER BY collision_id, posicion
LIMIT 20;


-- 9. Verificar que no existan vehículos
-- asociados a accidentes inexistentes

SELECT COUNT(*) AS registros_huerfanos

FROM staging.vehiculos_limpios AS v

LEFT JOIN staging.choques_limpios AS c
    ON v.collision_id = c.collision_id

WHERE c.collision_id IS NULL;
