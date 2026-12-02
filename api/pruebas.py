import json
import uuid
import os
from urllib.request import Request, urlopen
from urllib.error import HTTPError


BASE_URL = os.getenv("API_BASE_URL", "http://127.0.0.1:8000")

TABLAS = [
    "distritos",
    "ubicaciones",
    "accidentes",
    "tipos_vehiculo",
    "factores_contribuyentes",
    "vehiculos_involucrados"
]

exitos = 0
fallos = 0
creados = []

marca = "PRUEBA_" + uuid.uuid4().hex[:12]


def solicitud(metodo, ruta, datos=None):

    contenido = None

    if datos is not None:
        contenido = json.dumps(datos).encode("utf-8")

    peticion = Request(
        BASE_URL + ruta,
        data=contenido,
        method=metodo,
        headers={
            "Content-Type": "application/json"
        }
    )

    try:
        with urlopen(peticion, timeout=30) as respuesta:
            return respuesta.status, json.loads(
                respuesta.read()
            )

    except HTTPError as error:
        return error.code, json.loads(error.read())


def comprobar(nombre, condicion):

    global exitos, fallos

    if condicion:
        exitos += 1
        print(f"[OK] {nombre}")
    else:
        fallos += 1
        print(f"[ERROR] {nombre}")


def probar_tabla(tabla, datos, llaves, cambios):

    codigo, respuesta = solicitud(
        "POST", f"/{tabla}/", datos
    )

    comprobar(f"{tabla}: CREATE", codigo == 201)

    if codigo != 201:
        raise RuntimeError(respuesta)

    identificador = "/".join(
        str(respuesta[llave]) for llave in llaves
    )

    ruta = f"/{tabla}/{identificador}"

    creados.append((tabla, ruta))

    codigo, registro = solicitud("GET", ruta)

    comprobar(
        f"{tabla}: READ individual",
        codigo == 200 and registro == respuesta
    )

    codigo, registro = solicitud(
        "PATCH", ruta, cambios
    )

    comprobar(
        f"{tabla}: UPDATE",
        codigo == 200 and all(
            registro.get(k) == v
            for k, v in cambios.items()
        )
    )

    return respuesta


print("=" * 55)
print("PRUEBAS AUTOMATICAS - API ACCIDENTES NYC")
print("=" * 55)


try:

    # 1. Comprobar la conexion.

    codigo, respuesta = solicitud("GET", "/estado")

    comprobar(
        "Conexion con PostgreSQL",
        codigo == 200
        and respuesta.get("total_accidentes") == 91317
    )


    # 2. Probar la lectura de las seis tablas.

    for tabla in TABLAS:

        codigo, respuesta = solicitud(
            "GET", f"/{tabla}/?limite=5&offset=0"
        )

        comprobar(
            f"{tabla}: READ listado y paginacion",
            codigo == 200
            and isinstance(respuesta, list)
            and len(respuesta) == 5
        )


    # 3. Crear y actualizar un distrito ficticio.

    distrito = probar_tabla(
        "distritos",
        {"nombre": marca},
        ["distrito_id"],
        {"nombre": marca + "_MOD"}
    )


    # 4. Crear y actualizar un tipo de vehiculo.

    tipo = probar_tabla(
        "tipos_vehiculo",
        {"nombre": marca},
        ["tipo_id"],
        {"nombre": marca + "_MOD"}
    )


    # 5. Crear y actualizar un factor contribuyente.

    factor = probar_tabla(
        "factores_contribuyentes",
        {"nombre": marca},
        ["factor_id"],
        {"nombre": marca + "_MOD"}
    )


    # 6. Crear y actualizar una ubicacion.

    ubicacion = probar_tabla(
        "ubicaciones",
        {
            "distrito_id": distrito["distrito_id"],
            "calle_principal": marca
        },
        ["ubicacion_id"],
        {"calle_principal": marca + "_MOD"}
    )


    # 7. Crear y actualizar un accidente ficticio.

    accidente = probar_tabla(
        "accidentes",
        {
            "collision_id": uuid.uuid4().hex,
            "fecha": "2024-01-01",
            "hora": "12:00:00",
            "ubicacion_id": ubicacion["ubicacion_id"],
            "personas_lesionadas": 0,
            "personas_fallecidas": 0,
            "peatones_lesionados": 0,
            "peatones_fallecidos": 0,
            "ciclistas_lesionados": 0,
            "ciclistas_fallecidos": 0,
            "automovilistas_lesionados": 0,
            "automovilistas_fallecidos": 0
        },
        ["collision_id"],
        {"hora": "13:00:00"}
    )


    # 8. Probar una llave primaria compuesta.

    vehiculo = probar_tabla(
        "vehiculos_involucrados",
        {
            "collision_id": accidente["collision_id"],
            "posicion": 1,
            "tipo_id": tipo["tipo_id"],
            "factor_id": factor["factor_id"]
        },
        ["collision_id", "posicion"],
        {"factor_id": None}
    )


    # 9. Probar restricciones de integridad.

    codigo, respuesta = solicitud(
        "POST",
        "/distritos/",
        {"nombre": "BROOKLYN"}
    )

    comprobar("Restriccion UNIQUE", codigo == 409)


    codigo, respuesta = solicitud(
        "POST",
        "/ubicaciones/",
        {
            "distrito_id": 999999,
            "calle_principal": marca
        }
    )

    comprobar("Restriccion FOREIGN KEY", codigo == 409)


    codigo, respuesta = solicitud(
        "PATCH",
        f"/accidentes/{accidente['collision_id']}",
        {"personas_lesionadas": -1}
    )

    comprobar("Restriccion CHECK", codigo == 422)


except Exception as error:

    comprobar(f"Error durante las pruebas: {error}", False)


finally:

    # Eliminar exclusivamente los registros creados
    # por este programa, en orden inverso.

    print("\nELIMINACION DE REGISTROS DE PRUEBA\n")

    for tabla, ruta in reversed(creados):

        try:

            codigo, respuesta = solicitud("DELETE", ruta)

            comprobar(
                f"{tabla}: DELETE",
                codigo == 200
            )

            codigo, respuesta = solicitud("GET", ruta)

            comprobar(
                f"{tabla}: Registro eliminado",
                codigo == 404
            )

        except Exception as error:

            comprobar(
                f"No se pudo limpiar {ruta}: {error}",
                False
            )


# 10. Verificar que se conservaron los datos reales.

cantidades = {
    "distritos": 5,
    "ubicaciones": 63072,
    "accidentes": 91317,
    "tipos_vehiculo": 482,
    "factores_contribuyentes": 56,
    "vehiculos_involucrados": 172165
}

print("\nVERIFICACION FINAL\n")

for tabla, cantidad in cantidades.items():

    codigo, ultimo = solicitud(
        "GET",
        f"/{tabla}/?limite=1&offset={cantidad - 1}"
    )

    codigo2, adicional = solicitud(
        "GET",
        f"/{tabla}/?limite=1&offset={cantidad}"
    )

    comprobar(
        f"{tabla}: Se conservan {cantidad} registros",
        codigo == 200
        and len(ultimo) == 1
        and codigo2 == 200
        and adicional == []
    )


print("\n" + "=" * 55)
print(f"Pruebas exitosas: {exitos}")
print(f"Pruebas fallidas: {fallos}")
print(f"Total de pruebas: {exitos + fallos}")
print("=" * 55)

if fallos:
    raise SystemExit(1)
