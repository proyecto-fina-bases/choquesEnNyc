-- PROYECTO FINAL DE BASES DE DATOS
-- Accidentes vehiculares en Nueva York, 2024
-- Consultas avanzadas sobre el esquema normalizado


-- ==========================================
-- CONSULTA 1
-- Evolución mensual de accidentes
-- ==========================================

WITH mensual AS (

    SELECT
        DATE_TRUNC('month', fecha)::DATE AS mes,
        COUNT(*) AS accidentes,
        SUM(personas_lesionadas) AS lesionados,
        SUM(personas_fallecidas) AS fallecidos

    FROM nyc.accidentes

    GROUP BY DATE_TRUNC('month', fecha)

),

comparacion AS (

    SELECT
        *,
        LAG(accidentes) OVER (
            ORDER BY mes
        ) AS accidentes_mes_anterior

    FROM mensual

)

SELECT
    mes,
    accidentes,
    lesionados,
    fallecidos,
    accidentes_mes_anterior,

    ROUND(
        100.0 *
        (accidentes - accidentes_mes_anterior)
        / NULLIF(accidentes_mes_anterior, 0),
        2
    ) AS variacion_porcentual

FROM comparacion

ORDER BY mes;


-- ==========================================
-- CONSULTA 2
-- Horarios con mayor incidencia
-- ==========================================

WITH horarios AS (

    SELECT
        EXTRACT(HOUR FROM hora)::INTEGER AS hora_dia,
        COUNT(*) AS accidentes,
        SUM(personas_lesionadas) AS lesionados,
        SUM(personas_fallecidas) AS fallecidos

    FROM nyc.accidentes

    GROUP BY EXTRACT(HOUR FROM hora)

)

SELECT
    hora_dia,
    accidentes,
    lesionados,
    fallecidos,

    ROUND(
        100.0 * accidentes
        / SUM(accidentes) OVER (),
        2
    ) AS porcentaje_total,

    RANK() OVER (
        ORDER BY accidentes DESC
    ) AS ranking

FROM horarios

ORDER BY ranking;


-- ==========================================
-- CONSULTA 3
-- Accidentes por día de la semana
-- ==========================================

SELECT

    EXTRACT(ISODOW FROM fecha)::INTEGER
        AS numero_dia,

    CASE EXTRACT(ISODOW FROM fecha)::INTEGER

        WHEN 1 THEN 'Lunes'
        WHEN 2 THEN 'Martes'
        WHEN 3 THEN 'Miercoles'
        WHEN 4 THEN 'Jueves'
        WHEN 5 THEN 'Viernes'
        WHEN 6 THEN 'Sabado'
        WHEN 7 THEN 'Domingo'

    END AS dia,

    COUNT(*) AS accidentes,

    ROUND(
        COUNT(*)::NUMERIC
        / COUNT(DISTINCT fecha),
        2
    ) AS promedio_diario,

    SUM(personas_lesionadas) AS lesionados,
    SUM(personas_fallecidas) AS fallecidos

FROM nyc.accidentes

GROUP BY EXTRACT(ISODOW FROM fecha)

ORDER BY numero_dia;


-- ==========================================
-- CONSULTA 4
-- Gravedad de accidentes por distrito
-- ==========================================

WITH estadisticas AS (

    SELECT

        COALESCE(d.nombre, 'SIN DISTRITO')
            AS distrito,

        COUNT(*) AS accidentes,

        SUM(a.personas_lesionadas)
            AS lesionados,

        SUM(a.personas_fallecidas)
            AS fallecidos,

        COUNT(*) FILTER (

            WHERE a.personas_lesionadas > 0
               OR a.personas_fallecidas > 0

        ) AS accidentes_con_victimas

    FROM nyc.accidentes AS a

    JOIN nyc.ubicaciones AS u
        ON a.ubicacion_id = u.ubicacion_id

    LEFT JOIN nyc.distritos AS d
        ON u.distrito_id = d.distrito_id

    GROUP BY COALESCE(d.nombre, 'SIN DISTRITO')

)

SELECT
    *,

    ROUND(
        100.0 * accidentes_con_victimas
        / NULLIF(accidentes, 0),
        2
    ) AS porcentaje_con_victimas,

    RANK() OVER (
        ORDER BY accidentes DESC
    ) AS ranking_frecuencia

FROM estadisticas

ORDER BY ranking_frecuencia;


-- ==========================================
-- CONSULTA 5
-- Factores contribuyentes más frecuentes
-- ==========================================

SELECT

    f.nombre AS factor,

    COUNT(*) AS posiciones_registradas,

    COUNT(DISTINCT v.collision_id)
        AS accidentes_distintos,

    ROUND(

        100.0 * COUNT(DISTINCT v.collision_id)

        / (SELECT COUNT(*)
           FROM nyc.accidentes),

        2

    ) AS porcentaje_de_accidentes

FROM nyc.vehiculos_involucrados AS v

JOIN nyc.factores_contribuyentes AS f
    ON v.factor_id = f.factor_id

WHERE f.nombre NOT IN (
    'UNSPECIFIED',
    'DOES NOT APPLY'
)

GROUP BY f.factor_id, f.nombre

ORDER BY accidentes_distintos DESC

LIMIT 15;


-- ==========================================
-- CONSULTA 6
-- Factores asociados a accidentes con víctimas
-- ==========================================

WITH accidente_factor AS (

    SELECT DISTINCT
        collision_id,
        factor_id

    FROM nyc.vehiculos_involucrados

    WHERE factor_id IS NOT NULL

)

SELECT

    f.nombre AS factor,

    COUNT(*) AS accidentes,

    COUNT(*) FILTER (

        WHERE a.personas_lesionadas > 0
           OR a.personas_fallecidas > 0

    ) AS accidentes_con_victimas,

    ROUND(

        100.0 * COUNT(*) FILTER (

            WHERE a.personas_lesionadas > 0
               OR a.personas_fallecidas > 0

        ) / COUNT(*),

        2

    ) AS porcentaje_con_victimas,

    ROUND(
        AVG(a.personas_lesionadas),
        4
    ) AS promedio_lesionados,

    SUM(a.personas_fallecidas)
        AS fallecidos_en_accidentes

FROM accidente_factor AS af

JOIN nyc.accidentes AS a
    ON af.collision_id = a.collision_id

JOIN nyc.factores_contribuyentes AS f
    ON af.factor_id = f.factor_id

WHERE f.nombre NOT IN (
    'UNSPECIFIED',
    'DOES NOT APPLY'
)

GROUP BY f.factor_id, f.nombre

HAVING COUNT(*) >= 100

ORDER BY porcentaje_con_victimas DESC

LIMIT 15;


-- ==========================================
-- CONSULTA 7
-- Gravedad según tipo de vehículo
-- ==========================================

WITH accidente_tipo AS (

    SELECT DISTINCT
        collision_id,
        tipo_id

    FROM nyc.vehiculos_involucrados

    WHERE tipo_id IS NOT NULL

)

SELECT

    t.nombre AS tipo_vehiculo,

    COUNT(*) AS accidentes,

    COUNT(*) FILTER (

        WHERE a.personas_lesionadas > 0
           OR a.personas_fallecidas > 0

    ) AS accidentes_con_victimas,

    ROUND(

        100.0 * COUNT(*) FILTER (

            WHERE a.personas_lesionadas > 0
               OR a.personas_fallecidas > 0

        ) / COUNT(*),

        2

    ) AS porcentaje_con_victimas,

    ROUND(
        AVG(a.personas_lesionadas),
        4
    ) AS promedio_lesionados,

    SUM(a.personas_fallecidas)
        AS fallecidos_en_accidentes

FROM accidente_tipo AS at

JOIN nyc.accidentes AS a
    ON at.collision_id = a.collision_id

JOIN nyc.tipos_vehiculo AS t
    ON at.tipo_id = t.tipo_id

WHERE t.nombre NOT IN (
    'UNKNOWN',
    'UNK',
    'UNSPECIFIED'
)

GROUP BY t.tipo_id, t.nombre

HAVING COUNT(*) >= 100

ORDER BY porcentaje_con_victimas DESC

LIMIT 15;


-- ==========================================
-- CONSULTA 8
-- Posiciones de vehículos y gravedad
-- ==========================================

WITH cantidad_vehiculos AS (

    SELECT

        a.collision_id,

        COUNT(v.posicion)
            AS vehiculos_registrados

    FROM nyc.accidentes AS a

    LEFT JOIN nyc.vehiculos_involucrados AS v
        ON a.collision_id = v.collision_id

    GROUP BY a.collision_id

)

SELECT

    c.vehiculos_registrados,

    COUNT(*) AS accidentes,

    SUM(a.personas_lesionadas)
        AS lesionados,

    SUM(a.personas_fallecidas)
        AS fallecidos,

    ROUND(
        AVG(a.personas_lesionadas),
        4
    ) AS promedio_lesionados,

    ROUND(

        100.0 * COUNT(*) FILTER (

            WHERE a.personas_lesionadas > 0
               OR a.personas_fallecidas > 0

        ) / COUNT(*),

        2

    ) AS porcentaje_con_victimas

FROM cantidad_vehiculos AS c

JOIN nyc.accidentes AS a
    ON c.collision_id = a.collision_id

GROUP BY c.vehiculos_registrados

ORDER BY c.vehiculos_registrados;


-- ==========================================
-- CONSULTA 9
-- Promedio móvil de siete días
-- ==========================================

WITH calendario AS (

    SELECT GENERATE_SERIES(

        '2024-01-01'::DATE,
        '2024-12-31'::DATE,
        INTERVAL '1 day'

    )::DATE AS fecha

),

diario AS (

    SELECT

        fecha,
        COUNT(*) AS accidentes

    FROM nyc.accidentes

    GROUP BY fecha

),

serie AS (

    SELECT

        c.fecha,

        COALESCE(d.accidentes, 0)
            AS accidentes

    FROM calendario AS c

    LEFT JOIN diario AS d
        ON c.fecha = d.fecha

)

SELECT

    fecha,
    accidentes,

    CASE

        WHEN COUNT(*) OVER ventana = 7

        THEN ROUND(
            AVG(accidentes) OVER ventana,
            2
        )

    END AS promedio_movil_7_dias,

    SUM(accidentes) OVER (

        ORDER BY fecha

        ROWS BETWEEN UNBOUNDED PRECEDING
                 AND CURRENT ROW

    ) AS accidentes_acumulados

FROM serie

WINDOW ventana AS (

    ORDER BY fecha

    ROWS BETWEEN 6 PRECEDING
             AND CURRENT ROW

)

ORDER BY fecha;


-- ==========================================
-- CONSULTA 10
-- Calles con mayor concentración de accidentes
-- ==========================================

WITH calles AS (

    SELECT

        COALESCE(d.nombre, 'SIN DISTRITO')
            AS distrito,

        u.calle_principal AS calle,

        COUNT(*) AS accidentes,

        SUM(a.personas_lesionadas)
            AS lesionados,

        SUM(a.personas_fallecidas)
            AS fallecidos

    FROM nyc.accidentes AS a

    JOIN nyc.ubicaciones AS u
        ON a.ubicacion_id = u.ubicacion_id

    LEFT JOIN nyc.distritos AS d
        ON u.distrito_id = d.distrito_id

    WHERE u.calle_principal IS NOT NULL

    GROUP BY
        COALESCE(d.nombre, 'SIN DISTRITO'),
        u.calle_principal

)

SELECT

    *,

    DENSE_RANK() OVER (

        ORDER BY accidentes DESC

    ) AS ranking

FROM calles

ORDER BY accidentes DESC, distrito, calle

LIMIT 20;
