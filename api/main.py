from fastapi import FastAPI

from api.database import obtener_conexion
from api.crud import router


app = FastAPI(
    title="Accidentes Vehiculares NYC 2024",
    description=(
        "API REST para consultar y administrar "
        "los accidentes vehiculares registrados "
        "en Nueva York durante 2024."
    ),
    version="1.0.0"
)


@app.get("/")
def inicio():

    return {
        "proyecto": "Accidentes Vehiculares NYC 2024",
        "estado": "API activa",
        "documentacion": "/docs"
    }


@app.get("/estado")
def verificar_conexion():

    with obtener_conexion() as conexion:

        with conexion.cursor() as cursor:

            cursor.execute("""
                SELECT
                    current_database() AS base_de_datos,
                    current_user AS usuario,
                    COUNT(*) AS total_accidentes
                FROM nyc.accidentes;
            """)

            resultado = cursor.fetchone()

    return resultado


# Incorporar todas las operaciones CRUD.

app.include_router(router)
