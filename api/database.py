import os
from pathlib import Path

import psycopg
from psycopg.rows import dict_row
from dotenv import load_dotenv


# Leer las variables de entorno desde la raíz del proyecto.

BASE_DIR = Path(__file__).resolve().parent.parent

load_dotenv(BASE_DIR / ".env")


# Crear una conexión con PostgreSQL.

def obtener_conexion():

    return psycopg.connect(
        host="127.0.0.1",
        port=5432,
        dbname="choques_nyc",
        user="postgres",
        password=os.environ["POSTGRES_PASSWORD"],
        row_factory=dict_row
    )

