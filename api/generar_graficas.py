from pathlib import Path

import matplotlib

matplotlib.use("Agg")

import matplotlib.pyplot as plt

from api.database import obtener_conexion


CARPETA = Path("docs/graficas")
CARPETA.mkdir(parents=True, exist_ok=True)


# Ejecutar consultas SQL.

def consultar(consulta):

    with obtener_conexion() as conexion:

        with conexion.cursor() as cursor:

            cursor.execute(consulta)

            return cursor.fetchall()


# Guardar cada grafica como archivo PNG.

def guardar(nombre):

    plt.tight_layout()

    plt.savefig(
        CARPETA / nombre,
        dpi=200,
        bbox_inches="tight"
    )

    plt.close()

    print(f"[OK] {nombre}")


# ==========================================
# GRAFICA 1. ACCIDENTES POR MES
# ==========================================

datos = consultar("""
    SELECT
        EXTRACT(MONTH FROM fecha)::INTEGER AS mes,
        COUNT(*) AS accidentes
    FROM nyc.accidentes
    GROUP BY 1
    ORDER BY 1;
""")

meses = [
    "Ene", "Feb", "Mar", "Abr",
    "May", "Jun", "Jul", "Ago",
    "Sep", "Oct", "Nov", "Dic"
]

plt.figure(figsize=(10, 5))

plt.plot(
    [meses[d["mes"] - 1] for d in datos],
    [d["accidentes"] for d in datos],
    marker="o"
)

plt.title("Accidentes mensuales en Nueva York, 2024")
plt.xlabel("Mes")
plt.ylabel("Accidentes registrados")
plt.grid(alpha=0.25)

guardar("01_accidentes_mensuales.png")


# ==========================================
# GRAFICA 2. ACCIDENTES POR HORA
# ==========================================

datos = consultar("""
    SELECT
        EXTRACT(HOUR FROM hora)::INTEGER AS hora,
        COUNT(*) AS accidentes
    FROM nyc.accidentes
    GROUP BY 1
    ORDER BY 1;
""")

plt.figure(figsize=(11, 5))

plt.bar(
    [d["hora"] for d in datos],
    [d["accidentes"] for d in datos]
)

plt.xticks(range(24))
plt.title("Accidentes por hora del dia")
plt.xlabel("Hora")
plt.ylabel("Accidentes registrados")

guardar("02_accidentes_por_hora.png")


# ==========================================
# GRAFICA 3. DIA DE LA SEMANA
# ==========================================

datos = consultar("""
    SELECT
        EXTRACT(ISODOW FROM fecha)::INTEGER AS dia,
        COUNT(*)::NUMERIC /
        COUNT(DISTINCT fecha) AS promedio
    FROM nyc.accidentes
    GROUP BY 1
    ORDER BY 1;
""")

dias = [
    "Lunes", "Martes", "Miercoles",
    "Jueves", "Viernes", "Sabado", "Domingo"
]

plt.figure(figsize=(10, 5))

plt.bar(
    [dias[d["dia"] - 1] for d in datos],
    [float(d["promedio"]) for d in datos]
)

plt.title("Promedio diario de accidentes por dia de la semana")
plt.ylabel("Promedio de accidentes")
plt.xticks(rotation=20)

guardar("03_dias_semana.png")


# ==========================================
# GRAFICA 4. ACCIDENTES POR DISTRITO
# ==========================================

datos = consultar("""
    SELECT
        COALESCE(d.nombre, 'SIN DISTRITO') AS distrito,
        COUNT(*) AS accidentes
    FROM nyc.accidentes AS a
    JOIN nyc.ubicaciones AS u
        ON a.ubicacion_id = u.ubicacion_id
    LEFT JOIN nyc.distritos AS d
        ON u.distrito_id = d.distrito_id
    GROUP BY 1
    ORDER BY accidentes;
""")

plt.figure(figsize=(10, 5))

plt.barh(
    [d["distrito"] for d in datos],
    [d["accidentes"] for d in datos]
)

plt.title("Accidentes registrados por distrito")
plt.xlabel("Accidentes")

guardar("04_accidentes_distrito.png")


# ==========================================
# GRAFICA 5. FACTORES CONTRIBUYENTES
# ==========================================

datos = consultar("""
    SELECT
        f.nombre AS factor,
        COUNT(DISTINCT v.collision_id) AS accidentes
    FROM nyc.vehiculos_involucrados AS v
    JOIN nyc.factores_contribuyentes AS f
        ON v.factor_id = f.factor_id
    WHERE f.nombre NOT IN (
        'UNSPECIFIED', 'DOES NOT APPLY'
    )
    GROUP BY f.nombre
    ORDER BY accidentes DESC, f.nombre
    LIMIT 10;
""")

datos.reverse()

plt.figure(figsize=(12, 6))

plt.barh(
    [d["factor"] for d in datos],
    [d["accidentes"] for d in datos]
)

plt.title("Diez factores contribuyentes mas frecuentes")
plt.xlabel("Accidentes distintos")

guardar("05_factores_contribuyentes.png")


# ==========================================
# GRAFICA 6. GRAVEDAD POR TIPO DE VEHICULO
# ==========================================

datos = consultar("""
    WITH accidente_tipo AS (
        SELECT DISTINCT
            collision_id,
            tipo_id
        FROM nyc.vehiculos_involucrados
        WHERE tipo_id IS NOT NULL
    )
    SELECT
        t.nombre AS tipo,
        100.0 * COUNT(*) FILTER (
            WHERE a.personas_lesionadas > 0
               OR a.personas_fallecidas > 0
        ) / COUNT(*) AS porcentaje
    FROM accidente_tipo AS v
    JOIN nyc.accidentes AS a
        ON v.collision_id = a.collision_id
    JOIN nyc.tipos_vehiculo AS t
        ON v.tipo_id = t.tipo_id
    WHERE t.nombre NOT IN (
        'UNKNOWN', 'UNK', 'UNSPECIFIED'
    )
    GROUP BY t.nombre
    HAVING COUNT(*) >= 100
    ORDER BY porcentaje DESC, t.nombre
    LIMIT 15;
""")

datos.reverse()

plt.figure(figsize=(12, 7))

plt.barh(
    [d["tipo"] for d in datos],
    [float(d["porcentaje"]) for d in datos]
)

plt.xlim(0, 100)

plt.title("Accidentes con victimas segun tipo de vehiculo")
plt.xlabel("Porcentaje de accidentes con victimas")

guardar("06_gravedad_tipo_vehiculo.png")


# ==========================================
# GRAFICA 7. CANTIDAD DE VEHICULOS Y GRAVEDAD
# ==========================================

datos = consultar("""
    WITH cantidades AS (
        SELECT
            a.collision_id,
            COUNT(v.posicion) AS cantidad
        FROM nyc.accidentes AS a
        LEFT JOIN nyc.vehiculos_involucrados AS v
            ON a.collision_id = v.collision_id
        GROUP BY a.collision_id
    )
    SELECT
        c.cantidad,
        AVG(a.personas_lesionadas) AS promedio
    FROM cantidades AS c
    JOIN nyc.accidentes AS a
        ON c.collision_id = a.collision_id
    GROUP BY c.cantidad
    ORDER BY c.cantidad;
""")

plt.figure(figsize=(9, 5))

plt.bar(
    [str(d["cantidad"]) for d in datos],
    [float(d["promedio"]) for d in datos]
)

plt.title("Lesionados segun posiciones vehiculares registradas")
plt.xlabel("Posiciones de vehiculos registradas")
plt.ylabel("Promedio de lesionados")

guardar("07_vehiculos_y_gravedad.png")


# ==========================================
# GRAFICA 8. PROMEDIO MOVIL DE SIETE DIAS
# ==========================================

datos = consultar("""
    WITH calendario AS (
        SELECT GENERATE_SERIES(
            '2024-01-01'::DATE,
            '2024-12-31'::DATE,
            INTERVAL '1 day'
        )::DATE AS fecha
    ),
    diario AS (
        SELECT fecha, COUNT(*) AS accidentes
        FROM nyc.accidentes
        GROUP BY fecha
    ),
    serie AS (
        SELECT
            c.fecha,
            COALESCE(d.accidentes, 0) AS accidentes
        FROM calendario AS c
        LEFT JOIN diario AS d
            ON c.fecha = d.fecha
    )
    SELECT
        fecha,
        accidentes,
        CASE
            WHEN COUNT(*) OVER ventana = 7
            THEN AVG(accidentes) OVER ventana
        END AS promedio_movil
    FROM serie
    WINDOW ventana AS (
        ORDER BY fecha
        ROWS BETWEEN 6 PRECEDING
                 AND CURRENT ROW
    )
    ORDER BY fecha;
""")

plt.figure(figsize=(12, 6))

plt.plot(
    [d["fecha"] for d in datos],
    [d["accidentes"] for d in datos],
    alpha=0.35,
    label="Accidentes diarios"
)

plt.plot(
    [d["fecha"] for d in datos],
    [
        float(d["promedio_movil"])
        if d["promedio_movil"] is not None
        else float("nan")
        for d in datos
    ],
    linewidth=2,
    label="Promedio movil de 7 dias"
)

plt.title("Evolucion diaria de accidentes en 2024")
plt.xlabel("Fecha")
plt.ylabel("Accidentes")
plt.legend()
plt.grid(alpha=0.2)
plt.xticks(rotation=30)

guardar("08_promedio_movil.png")


print("\nTodas las graficas fueron generadas.")

