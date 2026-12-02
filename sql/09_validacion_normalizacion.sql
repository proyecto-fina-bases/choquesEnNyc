-- PROYECTO FINAL DE BASES DE DATOS
-- Accidentes vehiculares en Nueva York, 2024
-- Validación de la conservación de información


-- ==========================================
-- 1. RECONSTRUCCIÓN DE LOS ACCIDENTES
-- ==========================================

CREATE OR REPLACE VIEW nyc.v_accidentes_detalle AS

SELECT

    a.collision_id,
    a.fecha AS crash_date,
    a.hora AS crash_time,

    d.nombre AS borough,
    u.codigo_postal AS zip_code,
    u.latitud AS latitude,
    u.longitud AS longitude,

    u.calle_principal AS on_street_name,
    u.calle_alternativa AS off_street_name,
    u.calle_transversal AS cross_street_name,

    a.personas_lesionadas
        AS number_of_persons_injured,

    a.personas_fallecidas
        AS number_of_persons_killed,

    a.peatones_lesionados
        AS number_of_pedestrians_injured,

    a.peatones_fallecidos
        AS number_of_pedestrians_killed,

    a.ciclistas_lesionados
        AS number_of_cyclist_injured,

    a.ciclistas_fallecidos
        AS number_of_cyclist_killed,

    a.automovilistas_lesionados
        AS number_of_motorist_injured,

    a.automovilistas_fallecidos
        AS number_of_motorist_killed

FROM nyc.accidentes AS a

JOIN nyc.ubicaciones AS u
    ON a.ubicacion_id = u.ubicacion_id

LEFT JOIN nyc.distritos AS d
    ON u.distrito_id = d.distrito_id;


-- ==========================================
-- 2. RECONSTRUCCIÓN DE LOS VEHÍCULOS
-- ==========================================

CREATE OR REPLACE VIEW nyc.v_vehiculos_detalle AS

SELECT
    v.collision_id,
    v.posicion,
    t.nombre AS tipo_vehiculo,
    f.nombre AS factor_contribuyente

FROM nyc.vehiculos_involucrados AS v

LEFT JOIN nyc.tipos_vehiculo AS t
    ON v.tipo_id = t.tipo_id

LEFT JOIN nyc.factores_contribuyentes AS f
    ON v.factor_id = f.factor_id;


-- ==========================================
-- 3. COMPARACIÓN DE ACCIDENTES
-- ==========================================

WITH originales AS (

    SELECT
        collision_id,
        crash_date,
        crash_time,
        borough,
        zip_code,
        latitude,
        longitude,
        on_street_name,
        off_street_name,
        cross_street_name,
        number_of_persons_injured,
        number_of_persons_killed,
        number_of_pedestrians_injured,
        number_of_pedestrians_killed,
        number_of_cyclist_injured,
        number_of_cyclist_killed,
        number_of_motorist_injured,
        number_of_motorist_killed

    FROM staging.choques_limpios

),

faltantes AS (

    SELECT * FROM originales

    EXCEPT ALL

    SELECT * FROM nyc.v_accidentes_detalle

),

adicionales AS (

    SELECT * FROM nyc.v_accidentes_detalle

    EXCEPT ALL

    SELECT * FROM originales

)

SELECT

    (SELECT COUNT(*) FROM faltantes)
        AS accidentes_faltantes_o_modificados,

    (SELECT COUNT(*) FROM adicionales)
        AS accidentes_adicionales_o_modificados;


-- ==========================================
-- 4. COMPARACIÓN DE VEHÍCULOS
-- ==========================================

WITH faltantes AS (

    SELECT
        collision_id,
        posicion,
        tipo_vehiculo,
        factor_contribuyente

    FROM staging.vehiculos_limpios

    EXCEPT ALL

    SELECT *
    FROM nyc.v_vehiculos_detalle

),

adicionales AS (

    SELECT *
    FROM nyc.v_vehiculos_detalle

    EXCEPT ALL

    SELECT
        collision_id,
        posicion,
        tipo_vehiculo,
        factor_contribuyente

    FROM staging.vehiculos_limpios

)

SELECT

    (SELECT COUNT(*) FROM faltantes)
        AS vehiculos_faltantes_o_modificados,

    (SELECT COUNT(*) FROM adicionales)
        AS vehiculos_adicionales_o_modificados;


-- ==========================================
-- 5. VERIFICACIÓN DE REGISTROS HUÉRFANOS
-- ==========================================

SELECT
    'Accidentes sin ubicacion' AS verificacion,
    COUNT(*) AS inconsistencias

FROM nyc.accidentes AS a

LEFT JOIN nyc.ubicaciones AS u
    ON a.ubicacion_id = u.ubicacion_id

WHERE u.ubicacion_id IS NULL

UNION ALL

SELECT
    'Vehiculos sin accidente',
    COUNT(*)

FROM nyc.vehiculos_involucrados AS v

LEFT JOIN nyc.accidentes AS a
    ON v.collision_id = a.collision_id

WHERE a.collision_id IS NULL

UNION ALL

SELECT
    'Ubicaciones con distrito inexistente',
    COUNT(*)

FROM nyc.ubicaciones AS u

LEFT JOIN nyc.distritos AS d
    ON u.distrito_id = d.distrito_id

WHERE u.distrito_id IS NOT NULL
  AND d.distrito_id IS NULL

UNION ALL

SELECT
    'Vehiculos con tipo inexistente',
    COUNT(*)

FROM nyc.vehiculos_involucrados AS v

LEFT JOIN nyc.tipos_vehiculo AS t
    ON v.tipo_id = t.tipo_id

WHERE v.tipo_id IS NOT NULL
  AND t.tipo_id IS NULL

UNION ALL

SELECT
    'Vehiculos con factor inexistente',
    COUNT(*)

FROM nyc.vehiculos_involucrados AS v

LEFT JOIN nyc.factores_contribuyentes AS f
    ON v.factor_id = f.factor_id

WHERE v.factor_id IS NOT NULL
  AND f.factor_id IS NULL;


-- ==========================================
-- 6. REDUCCIÓN DE REDUNDANCIA GEOGRÁFICA
-- ==========================================

SELECT

    (SELECT COUNT(*)
     FROM staging.choques_limpios)
        AS registros_geograficos_originales,

    (SELECT COUNT(*)
     FROM nyc.ubicaciones)
        AS combinaciones_geograficas_distintas,

    (SELECT COUNT(*)
     FROM staging.choques_limpios)

    -

    (SELECT COUNT(*)
     FROM nyc.ubicaciones)
        AS repeticiones_eliminadas;


-- ==========================================
-- 7. ACCIDENTES SIN VEHÍCULOS REGISTRADOS
-- ==========================================

SELECT COUNT(*) AS accidentes_sin_vehiculos

FROM nyc.accidentes AS a

WHERE NOT EXISTS (

    SELECT 1
    FROM nyc.vehiculos_involucrados AS v
    WHERE v.collision_id = a.collision_id

);


-- ==========================================
-- 8. VERIFICAR RESTRICCIONES DEL ESQUEMA
-- ==========================================

SELECT
    table_name,
    constraint_name,
    constraint_type

FROM information_schema.table_constraints

WHERE table_schema = 'nyc'
  AND constraint_type IN (
      'PRIMARY KEY',
      'FOREIGN KEY',
      'UNIQUE'
  )

ORDER BY
    table_name,
    constraint_type;

