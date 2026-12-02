from fastapi import APIRouter, HTTPException, Query, Body
from psycopg import sql, errors

from api.database import obtener_conexion


router = APIRouter()


# ==========================================
# CONFIGURACION DE LAS TABLAS
# ==========================================

TABLAS = {

    "distritos": {
        "pk": ["distrito_id"],
        "campos": ["nombre"],
        "requeridos": ["nombre"]
    },

    "ubicaciones": {
        "pk": ["ubicacion_id"],
        "campos": [
            "distrito_id",
            "codigo_postal",
            "latitud",
            "longitud",
            "calle_principal",
            "calle_alternativa",
            "calle_transversal"
        ],
        "requeridos": []
    },

    "accidentes": {
        "pk": ["collision_id"],
        "campos": [
            "collision_id",
            "fecha",
            "hora",
            "ubicacion_id",
            "personas_lesionadas",
            "personas_fallecidas",
            "peatones_lesionados",
            "peatones_fallecidos",
            "ciclistas_lesionados",
            "ciclistas_fallecidos",
            "automovilistas_lesionados",
            "automovilistas_fallecidos"
        ],
        "requeridos": [
            "collision_id",
            "fecha",
            "hora",
            "ubicacion_id",
            "personas_lesionadas",
            "personas_fallecidas",
            "peatones_lesionados",
            "peatones_fallecidos",
            "ciclistas_lesionados",
            "ciclistas_fallecidos",
            "automovilistas_lesionados",
            "automovilistas_fallecidos"
        ]
    },

    "tipos_vehiculo": {
        "pk": ["tipo_id"],
        "campos": ["nombre"],
        "requeridos": ["nombre"]
    },

    "factores_contribuyentes": {
        "pk": ["factor_id"],
        "campos": ["nombre"],
        "requeridos": ["nombre"]
    },

    "vehiculos_involucrados": {
        "pk": ["collision_id", "posicion"],
        "campos": [
            "collision_id",
            "posicion",
            "tipo_id",
            "factor_id"
        ],
        "requeridos": [
            "collision_id",
            "posicion"
        ]
    }
}


# ==========================================
# EJECUCION DE CONSULTAS Y MANEJO DE ERRORES
# ==========================================

def ejecutar(consulta, parametros=(), muchos=False):

    try:

        with obtener_conexion() as conexion:

            with conexion.cursor() as cursor:

                cursor.execute(consulta, parametros)

                if muchos:
                    return cursor.fetchall()

                return cursor.fetchone()

    except errors.UniqueViolation:

        raise HTTPException(
            status_code=409,
            detail="El registro ya existe o viola una restriccion UNIQUE."
        )

    except errors.ForeignKeyViolation:

        raise HTTPException(
            status_code=409,
            detail="La operacion viola una llave foranea."
        )

    except (
        errors.CheckViolation,
        errors.NotNullViolation,
        errors.DataException
    ):

        raise HTTPException(
            status_code=422,
            detail="Los datos no cumplen las restricciones de la tabla."
        )

    except errors.OperationalError:

        raise HTTPException(
            status_code=503,
            detail="No fue posible conectar con PostgreSQL."
        )


# ==========================================
# VALIDACION DE CAMPOS
# ==========================================

def validar_campos(tabla, datos, actualizar=False):

    permitidos = set(TABLAS[tabla]["campos"])

    if actualizar:
        permitidos -= set(TABLAS[tabla]["pk"])

    incorrectos = set(datos) - permitidos

    if incorrectos:

        raise HTTPException(
            status_code=422,
            detail={
                "campos_no_permitidos": sorted(incorrectos)
            }
        )

    if not actualizar:

        faltantes = set(
            TABLAS[tabla]["requeridos"]
        ) - set(datos)

        if faltantes:

            raise HTTPException(
                status_code=422,
                detail={
                    "campos_faltantes": sorted(faltantes)
                }
            )

    if not datos:

        raise HTTPException(
            status_code=422,
            detail="Debes proporcionar al menos un campo."
        )

    for valor in datos.values():

        if isinstance(valor, (dict, list)):

            raise HTTPException(
                status_code=422,
                detail="Los atributos deben contener valores simples."
            )


# ==========================================
# CONSTRUIR CONDICIONES DE LLAVES PRIMARIAS
# ==========================================

def condicion_pk(tabla):

    return sql.SQL(" AND ").join(

        sql.SQL("{} = %s").format(
            sql.Identifier(campo)
        )

        for campo in TABLAS[tabla]["pk"]

    )


# ==========================================
# READ: CONSULTAR MULTIPLES REGISTROS
# ==========================================

def listar(tabla, limite, offset):

    consulta = sql.SQL(
        "SELECT * FROM {} ORDER BY {} LIMIT %s OFFSET %s"
    ).format(

        sql.Identifier("nyc", tabla),

        sql.SQL(", ").join(
            sql.Identifier(campo)
            for campo in TABLAS[tabla]["pk"]
        )

    )

    return ejecutar(
        consulta,
        (limite, offset),
        muchos=True
    )


# ==========================================
# READ: CONSULTAR UN REGISTRO
# ==========================================

def consultar(tabla, valores_pk):

    consulta = sql.SQL(
        "SELECT * FROM {} WHERE {}"
    ).format(

        sql.Identifier("nyc", tabla),
        condicion_pk(tabla)

    )

    resultado = ejecutar(
        consulta,
        valores_pk
    )

    if resultado is None:

        raise HTTPException(
            status_code=404,
            detail="Registro no encontrado."
        )

    return resultado


# ==========================================
# CREATE: INSERTAR UN REGISTRO
# ==========================================

def crear(tabla, datos):

    validar_campos(tabla, datos)

    consulta = sql.SQL(
        "INSERT INTO {} ({}) VALUES ({}) RETURNING *"
    ).format(

        sql.Identifier("nyc", tabla),

        sql.SQL(", ").join(
            sql.Identifier(campo)
            for campo in datos
        ),

        sql.SQL(", ").join(
            sql.Placeholder()
            for campo in datos
        )

    )

    return ejecutar(
        consulta,
        tuple(datos.values())
    )


# ==========================================
# UPDATE: MODIFICAR UN REGISTRO
# ==========================================

def actualizar(tabla, valores_pk, datos):

    validar_campos(
        tabla,
        datos,
        actualizar=True
    )

    consulta = sql.SQL(
        "UPDATE {} SET {} WHERE {} RETURNING *"
    ).format(

        sql.Identifier("nyc", tabla),

        sql.SQL(", ").join(

            sql.SQL("{} = %s").format(
                sql.Identifier(campo)
            )

            for campo in datos
        ),

        condicion_pk(tabla)

    )

    resultado = ejecutar(

        consulta,

        tuple(datos.values()) + tuple(valores_pk)

    )

    if resultado is None:

        raise HTTPException(
            status_code=404,
            detail="Registro no encontrado."
        )

    return resultado


# ==========================================
# DELETE: ELIMINAR UN REGISTRO
# ==========================================

def eliminar(tabla, valores_pk):

    consulta = sql.SQL(
        "DELETE FROM {} WHERE {} RETURNING *"
    ).format(

        sql.Identifier("nyc", tabla),
        condicion_pk(tabla)

    )

    resultado = ejecutar(
        consulta,
        valores_pk
    )

    if resultado is None:

        raise HTTPException(
            status_code=404,
            detail="Registro no encontrado."
        )

    return {
        "mensaje": "Registro eliminado correctamente.",
        "registro": resultado
    }


# ==========================================
# GENERACION DE ENDPOINTS
# ==========================================

def registrar_rutas(tabla):

    subrouter = APIRouter(
        prefix=f"/{tabla}",
        tags=[tabla]
    )


    @subrouter.get(
        "/",
        summary=f"Listar {tabla}"
    )
    def obtener_lista(

        limite: int = Query(20, ge=1, le=500),
        offset: int = Query(0, ge=0)

    ):

        return listar(tabla, limite, offset)


    @subrouter.post(
        "/",
        status_code=201,
        summary=f"Crear registro en {tabla}"
    )
    def crear_registro(datos: dict = Body(...)):

        return crear(tabla, datos)


    # Tablas con llave primaria simple.

    if len(TABLAS[tabla]["pk"]) == 1:


        @subrouter.get(
            "/{id}",
            summary=f"Consultar registro de {tabla}"
        )
        def obtener_registro(id: str):

            return consultar(tabla, (id,))


        @subrouter.patch(
            "/{id}",
            summary=f"Actualizar registro de {tabla}"
        )
        def actualizar_registro(
            id: str,
            datos: dict = Body(...)
        ):

            return actualizar(
                tabla,
                (id,),
                datos
            )


        @subrouter.delete(
            "/{id}",
            summary=f"Eliminar registro de {tabla}"
        )
        def eliminar_registro(id: str):

            return eliminar(tabla, (id,))


    # Tabla con llave primaria compuesta.

    else:


        @subrouter.get(
            "/{collision_id}/{posicion}",
            summary="Consultar vehiculo involucrado"
        )
        def obtener_vehiculo(
            collision_id: str,
            posicion: int
        ):

            return consultar(
                tabla,
                (collision_id, posicion)
            )


        @subrouter.patch(
            "/{collision_id}/{posicion}",
            summary="Actualizar vehiculo involucrado"
        )
        def actualizar_vehiculo(
            collision_id: str,
            posicion: int,
            datos: dict = Body(...)
        ):

            return actualizar(
                tabla,
                (collision_id, posicion),
                datos
            )


        @subrouter.delete(
            "/{collision_id}/{posicion}",
            summary="Eliminar vehiculo involucrado"
        )
        def eliminar_vehiculo(
            collision_id: str,
            posicion: int
        ):

            return eliminar(
                tabla,
                (collision_id, posicion)
            )


    router.include_router(subrouter)


# Registrar las operaciones de las seis tablas.

for nombre_tabla in TABLAS:

    registrar_rutas(nombre_tabla)
