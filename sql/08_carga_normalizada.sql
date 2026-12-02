-- PROYECTO FINAL DE BASES DE DATOS
-- Accidentes vehiculares en Nueva York, 2024
-- Carga del esquema normalizado


BEGIN;


-- ==========================================
-- 1. CARGA DE DISTRITOS
-- ==========================================

INSERT INTO nyc.distritos (nombre)

SELECT DISTINCT borough
FROM staging.choques_limpios
WHERE borough IS NOT NULL
ORDER BY borough;


-- ==========================================
-- 2. CARGA DE TIPOS DE VEHÍCULOS
-- ==========================================

INSERT INTO nyc.tipos_vehiculo (nombre)

SELECT DISTINCT tipo_vehiculo
FROM staging.vehiculos_limpios
WHERE tipo_vehiculo IS NOT NULL
ORDER BY tipo_vehiculo;


-- ==========================================
-- 3. CARGA DE FACTORES CONTRIBUYENTES
-- ==========================================

INSERT INTO nyc.factores_contribuyentes (nombre)

SELECT DISTINCT factor_contribuyente
FROM staging.vehiculos_limpios
WHERE factor_contribuyente IS NOT NULL
ORDER BY factor_contribuyente;


-- ==========================================
-- 4. CARGA DE UBICACIONES
-- ==========================================

INSERT INTO nyc.ubicaciones (

    distrito_id,
    codigo_postal,
    latitud,
    longitud,
    calle_principal,
    calle_alternativa,
    calle_transversal

)

SELECT DISTINCT

    d.distrito_id,
    c.zip_code,
    c.latitude,
    c.longitude,
    c.on_street_name,
    c.off_street_name,
    c.cross_street_name

FROM staging.choques_limpios AS c

LEFT JOIN nyc.distritos AS d
    ON c.borough = d.nombre;


-- ==========================================
-- 5. CARGA DE ACCIDENTES
-- ==========================================

INSERT INTO nyc.accidentes (

    collision_id,
    fecha,
    hora,
    ubicacion_id,
    personas_lesionadas,
    personas_fallecidas,
    peatones_lesionados,
    peatones_fallecidos,
    ciclistas_lesionados,
    ciclistas_fallecidos,
    automovilistas_lesionados,
    automovilistas_fallecidos

)

SELECT

    c.collision_id,
    c.crash_date,
    c.crash_time,
    u.ubicacion_id,
    c.number_of_persons_injured,
    c.number_of_persons_killed,
    c.number_of_pedestrians_injured,
    c.number_of_pedestrians_killed,
    c.number_of_cyclist_injured,
    c.number_of_cyclist_killed,
    c.number_of_motorist_injured,
    c.number_of_motorist_killed

FROM staging.choques_limpios AS c

LEFT JOIN nyc.distritos AS d
    ON c.borough = d.nombre

JOIN nyc.ubicaciones AS u

    ON JSONB_BUILD_ARRAY(
        d.distrito_id,
        c.zip_code,
        c.latitude,
        c.longitude,
        c.on_street_name,
        c.off_street_name,
        c.cross_street_name
    )

    = JSONB_BUILD_ARRAY(
        u.distrito_id,
        u.codigo_postal,
        u.latitud,
        u.longitud,
        u.calle_principal,
        u.calle_alternativa,
        u.calle_transversal
    );


-- ==========================================
-- 6. CARGA DE VEHÍCULOS INVOLUCRADOS
-- ==========================================

INSERT INTO nyc.vehiculos_involucrados (

    collision_id,
    posicion,
    tipo_id,
    factor_id

)

SELECT

    v.collision_id,
    v.posicion,
    t.tipo_id,
    f.factor_id

FROM staging.vehiculos_limpios AS v

LEFT JOIN nyc.tipos_vehiculo AS t
    ON v.tipo_vehiculo = t.nombre

LEFT JOIN nyc.factores_contribuyentes AS f
    ON v.factor_contribuyente = f.nombre;


-- ==========================================
-- 7. VALIDACIÓN ANTES DE CONFIRMAR
-- ==========================================

DO $$
BEGIN

    IF (SELECT COUNT(*) FROM nyc.accidentes)
       <>
       (SELECT COUNT(*) FROM staging.choques_limpios)
    THEN
        RAISE EXCEPTION
            'La cantidad de accidentes no coincide';
    END IF;

    IF (SELECT COUNT(*) FROM nyc.vehiculos_involucrados)
       <>
       (SELECT COUNT(*) FROM staging.vehiculos_limpios)
    THEN
        RAISE EXCEPTION
            'La cantidad de vehículos no coincide';
    END IF;

END;
$$;


COMMIT;


-- ==========================================
-- 8. CANTIDAD DE REGISTROS POR TABLA
-- ==========================================

SELECT
    'distritos' AS tabla,
    COUNT(*) AS registros
FROM nyc.distritos

UNION ALL

SELECT
    'ubicaciones',
    COUNT(*)
FROM nyc.ubicaciones

UNION ALL

SELECT
    'accidentes',
    COUNT(*)
FROM nyc.accidentes

UNION ALL

SELECT
    'tipos_vehiculo',
    COUNT(*)
FROM nyc.tipos_vehiculo

UNION ALL

SELECT
    'factores_contribuyentes',
    COUNT(*)
FROM nyc.factores_contribuyentes

UNION ALL

SELECT
    'vehiculos_involucrados',
    COUNT(*)
FROM nyc.vehiculos_involucrados;


-- ==========================================
-- 9. COMPARACIÓN DE ACCIDENTES
-- ==========================================

SELECT

    (SELECT COUNT(*)
     FROM staging.choques_limpios)
        AS accidentes_staging,

    (SELECT COUNT(*)
     FROM nyc.accidentes)
        AS accidentes_normalizados;


-- ==========================================
-- 10. COMPARACIÓN DE VEHÍCULOS
-- ==========================================

SELECT

    (SELECT COUNT(*)
     FROM staging.vehiculos_limpios)
        AS vehiculos_staging,

    (SELECT COUNT(*)
     FROM nyc.vehiculos_involucrados)
        AS vehiculos_normalizados;


-- ==========================================
-- 11. VERIFICACIÓN DE VÍCTIMAS
-- ==========================================

SELECT

    SUM(personas_lesionadas)
        AS total_lesionados,

    SUM(personas_fallecidas)
        AS total_fallecidos,

    SUM(peatones_lesionados)
        AS peatones_lesionados,

    SUM(ciclistas_lesionados)
        AS ciclistas_lesionados,

    SUM(automovilistas_lesionados)
        AS automovilistas_lesionados

FROM nyc.accidentes;


-- ==========================================
-- 12. MUESTRA DE LOS DATOS NORMALIZADOS
-- ==========================================

SELECT

    a.collision_id,
    a.fecha,
    a.hora,
    d.nombre AS distrito,
    v.posicion,
    t.nombre AS tipo_vehiculo,
    f.nombre AS factor_contribuyente

FROM nyc.accidentes AS a

JOIN nyc.ubicaciones AS u
    ON a.ubicacion_id = u.ubicacion_id

LEFT JOIN nyc.distritos AS d
    ON u.distrito_id = d.distrito_id

LEFT JOIN nyc.vehiculos_involucrados AS v
    ON a.collision_id = v.collision_id

LEFT JOIN nyc.tipos_vehiculo AS t
    ON v.tipo_id = t.tipo_id

LEFT JOIN nyc.factores_contribuyentes AS f
    ON v.factor_id = f.factor_id

ORDER BY a.collision_id, v.posicion

LIMIT 15;
