# Accidentes vehiculares en Nueva York, 2024

**Proyecto final de Bases de Datos**

Instituto Tecnológico Autónomo de México (ITAM)

## 1. Introducción

Los accidentes vehiculares constituyen un problema de seguridad
vial y salud pública. El análisis de los registros de accidentes
permite identificar patrones temporales, geográficos y vehiculares,
así como estudiar los factores asociados con su frecuencia y gravedad.

Este proyecto desarrolla una base de datos relacional a partir
de registros públicos de accidentes vehiculares en Nueva York
durante 2024.

El sistema integra procesos de extracción, carga, limpieza,
normalización, análisis mediante SQL y administración de
información mediante una API REST.

## 2. Objetivos

### Objetivo general

Diseñar e implementar una base de datos relacional normalizada
hasta cuarta forma normal, bajo las dependencias semánticas
identificadas, que permita almacenar, consultar y analizar
los accidentes vehiculares registrados en Nueva York durante 2024.

### Objetivos específicos

- Obtener información de una fuente pública de datos.
- Identificar inconsistencias y problemas de calidad.
- Realizar la limpieza y transformación mediante SQL.
- Diseñar un esquema relacional con restricciones de integridad.
- Justificar la normalización desde 1NF hasta 4NF.
- Verificar la conservación de información.
- Desarrollar consultas SQL avanzadas.
- Identificar patrones temporales, geográficos y vehiculares.
- Implementar una API REST con operaciones CRUD.
- Garantizar la reproducibilidad del proyecto.

## 3. Fuente de datos

**Nombre:** Motor Vehicle Collisions - Crashes.

**Proveedor:** NYC Open Data.

**Fuente original:**

https://data.cityofnewyork.us/d/h9gi-nx95

**API de descarga:**

https://data.cityofnewyork.us/resource/h9gi-nx95.csv

**Periodo seleccionado:** 1 de enero a 31 de diciembre de 2024.

**Formato:** CSV.

La extracción utilizada contiene:

| Indicador | Cantidad |
|---|---:|
| Accidentes registrados | 91,317 |
| Atributos originales | 29 |
| Posiciones vehiculares registradas | 172,165 |
| Distritos | 5 |
| Categorías vehiculares estandarizadas | 482 |
| Factores contribuyentes | 56 |

Se seleccionó un año completo para mantener un periodo
de análisis definido y reducir el volumen de información
respecto del conjunto histórico completo.

Los datos proceden de una fuente que puede actualizarse.
Una descarga posterior podría presentar diferencias
respecto de la extracción utilizada en este proyecto.

## 4. Tecnologías utilizadas

| Tecnología | Función |
|---|---|
| PostgreSQL 16 | Sistema gestor de bases de datos |
| SQL | Limpieza, transformación y análisis |
| PL/pgSQL | Validaciones y control de errores |
| Docker | Contenedor de PostgreSQL |
| Docker Compose | Configuración de infraestructura |
| Python | Implementación de API y visualización |
| FastAPI | Desarrollo de API REST |
| Psycopg | Conexión entre Python y PostgreSQL |
| Uvicorn | Servidor de la API |
| Swagger UI | Documentación y pruebas interactivas |
| Matplotlib | Generación de gráficas |
| Mermaid | Diagrama entidad-relación |
| GitHub Codespaces | Entorno de desarrollo |
| Git | Control de versiones |

## 5. Arquitectura del sistema

```mermaid
flowchart TD
    A[NYC Open Data] --> B[Archivo CSV]
    B --> C[PostgreSQL: staging]
    C --> D[Limpieza mediante SQL]
    D --> E[Transformacion de vehiculos]
    E --> F[Esquema normalizado NYC]
    F --> G[Consultas avanzadas SQL]
    G --> H[Graficas y resultados]
    F --> I[FastAPI]
    I --> J[Swagger UI]
    I --> K[Pruebas automaticas]
```

El esquema staging conserva los datos originales y las
transformaciones intermedias.

El esquema nyc contiene las seis tablas definitivas.

La API interactúa exclusivamente con el esquema normalizado.

## 6. Organización del repositorio

```text
choquesEnNyc/
├── api/
│   ├── __init__.py
│   ├── database.py
│   ├── crud.py
│   ├── main.py
│   ├── pruebas.py
│   ├── generar_graficas.py
│   └── requirements.txt
├── data/
│   └── choques_2024.csv
├── docs/
│   ├── graficas/
│   ├── diagrama_ER.md
│   ├── diccionario_datos.md
│   ├── normalizacion.md
│   ├── diagnostico.txt
│   └── resultados de las distintas etapas
├── sql/
│   ├── 01_staging.sql
│   ├── 02_carga_inicial.sql
│   ├── 03_analisis_exploratorio.sql
│   ├── 04_diagnostico.sql
│   ├── 05_limpieza.sql
│   ├── 06_transformacion_vehiculos.sql
│   ├── 07_esquema_normalizado.sql
│   ├── 08_carga_normalizada.sql
│   ├── 09_validacion_normalizacion.sql
│   └── 10_consultas_avanzadas.sql
├── compose.yaml
├── .env.example
├── .gitignore
└── README.md
```

El archivo CSV se genera mediante la descarga documentada
en las instrucciones de instalación y no se incluye
directamente en el repositorio.

## 7. Metodología

### 7.1. Extracción y carga inicial

Los datos se descargaron en formato CSV mediante
la API pública de NYC Open Data.

Posteriormente se creó una tabla de preparación
en PostgreSQL y se importaron los registros mediante COPY.

La carga inicial produjo 91,317 registros.

### 7.2. Análisis exploratorio

Se analizaron:

- Tipos de datos.
- Valores nulos.
- Identificadores únicos.
- Distribución de categorías.
- Coordenadas geográficas.
- Consistencia de cantidades de víctimas.
- Grupos repetidos de atributos vehiculares.
- Posiciones con información incompleta.

### 7.3. Limpieza de datos

La limpieza se realizó mediante SQL.

| Indicador | Antes | Después |
|---|---:|---:|
| Accidentes registrados | 91,317 | 91,317 |
| Identificadores únicos | 91,317 | 91,317 |
| Coordenadas iguales a cero | 528 | 0 |
| Categorías del primer vehículo | 400 | 312 |
| Discrepancias en lesionados | 1,767 | 1,767 |
| Discrepancias en fallecidos | 11 | 11 |

Las operaciones principales consistieron en:

- Conversión de atributos a tipos de datos adecuados.
- Estandarización de categorías textuales.
- Eliminación de espacios innecesarios.
- Sustitución de coordenadas inválidas por NULL.
- Identificación de información geográfica redundante.
- Conservación de registros con información incompleta.

Se conservaron las discrepancias originales en cantidades
de víctimas debido a que no existe evidencia suficiente
para determinar qué valores deberían sustituirlas.

No se eliminaron accidentes durante la limpieza.

### 7.4. Transformación de vehículos

La estructura original contiene cinco posiciones de vehículos,
cada una con un tipo y un factor contribuyente asociado.

Mediante CROSS JOIN LATERAL y VALUES se transformaron
los grupos repetidos de columnas en filas.

Se obtuvieron 172,165 posiciones vehiculares registradas.

| Posiciones registradas | Accidentes |
|---:|---:|
| 0 | 522 |
| 1 | 20,501 |
| 2 | 62,101 |
| 3 | 5,999 |
| 4 | 1,505 |
| 5 | 689 |

Se utilizó la llave primaria compuesta:

(collision_id, posicion)

Las posiciones completamente vacías no se almacenaron,
pero los accidentes asociados se conservaron.

## 8. Diseño relacional y normalización

El esquema definitivo está formado por seis entidades.

| Tabla | Registros |
|---|---:|
| distritos | 5 |
| ubicaciones | 63,072 |
| accidentes | 91,317 |
| tipos_vehiculo | 482 |
| factores_contribuyentes | 56 |
| vehiculos_involucrados | 172,165 |
| **Total** | **327,097** |

### Diagrama entidad-relación

```mermaid
erDiagram
    DISTRITOS o|--o{ UBICACIONES : pertenece
    UBICACIONES ||--o{ ACCIDENTES : localiza
    ACCIDENTES ||--o{ VEHICULOS_INVOLUCRADOS : registra
    TIPOS_VEHICULO o|--o{ VEHICULOS_INVOLUCRADOS : clasifica
    FACTORES_CONTRIBUYENTES o|--o{ VEHICULOS_INVOLUCRADOS : describe

    DISTRITOS {
        integer distrito_id PK
        text nombre UK
    }

    UBICACIONES {
        integer ubicacion_id PK
        integer distrito_id FK
        text codigo_postal
        numeric latitud
        numeric longitud
        text calle_principal
        text calle_alternativa
        text calle_transversal
    }

    ACCIDENTES {
        text collision_id PK
        date fecha
        time hora
        integer ubicacion_id FK
        integer personas_lesionadas
        integer personas_fallecidas
        integer peatones_lesionados
        integer peatones_fallecidos
        integer ciclistas_lesionados
        integer ciclistas_fallecidos
        integer automovilistas_lesionados
        integer automovilistas_fallecidos
    }

    VEHICULOS_INVOLUCRADOS {
        text collision_id PK,FK
        smallint posicion PK
        integer tipo_id FK
        integer factor_id FK
    }

    TIPOS_VEHICULO {
        integer tipo_id PK
        text nombre UK
    }

    FACTORES_CONTRIBUYENTES {
        integer factor_id PK
        text nombre UK
    }
```

### Formas normales

- **1NF:** representación de atributos atómicos y
  reorganización de los grupos repetidos de vehículos.
- **2NF:** eliminación de dependencias parciales mediante
  la separación de accidentes y posiciones vehiculares.
- **3NF:** separación de catálogos y atributos geográficos
  para evitar dependencias transitivas en el diseño.
- **BCNF:** los determinantes de las dependencias funcionales
  no triviales identificadas son superllaves.
- **4NF:** conservación de la asociación entre tipos
  vehiculares y factores, sin introducir conjuntos
  multivaluados independientes inexistentes.

El cumplimiento de BCNF y 4NF se establece bajo las
dependencias semánticas identificadas para el modelo.

La justificación detallada se encuentra en:

- [Documento de normalización](docs/normalizacion.md)
- [Diccionario de datos](docs/diccionario_datos.md)
- [Diagrama entidad-relación](docs/diagrama_ER.md)

### Reducción de redundancia

Se pasó de 91,317 registros con información geográfica
a 63,072 combinaciones geográficas distintas.

Se eliminaron 28,245 repeticiones de información
geográfica, equivalentes aproximadamente al 30.93 %.

Este porcentaje no representa directamente una reducción
del tamaño total de almacenamiento.

## 9. Validación de integridad

Se utilizaron vistas para reconstruir la información
de las tablas normalizadas y compararla con las tablas
limpias mediante EXCEPT ALL en ambas direcciones.

| Verificación | Diferencias |
|---|---:|
| Accidentes faltantes o modificados | 0 |
| Accidentes adicionales o modificados | 0 |
| Vehículos faltantes o modificados | 0 |
| Vehículos adicionales o modificados | 0 |
| Registros huérfanos | 0 |

Las pruebas se repitieron después de ejecutar las
operaciones CRUD de la API.

No se detectaron modificaciones en los atributos
comparados de los registros originales.

Evidencias:

- [Validación inicial](docs/resultados_validacion.txt)
- [Validación final](docs/resultados_validacion_final.txt)

## 10. Consultas SQL avanzadas

Se desarrollaron diez consultas para responder preguntas
relacionadas con frecuencia y gravedad de accidentes.

| Consulta | Objetivo |
|---|---|
| 1 | Evolución mensual y variación porcentual |
| 2 | Horarios con mayor frecuencia |
| 3 | Promedio por día de la semana |
| 4 | Gravedad por distrito |
| 5 | Factores contribuyentes más frecuentes |
| 6 | Gravedad asociada con factores |
| 7 | Gravedad según tipo de vehículo |
| 8 | Posiciones vehiculares y gravedad |
| 9 | Promedio móvil de siete días |
| 10 | Vías con mayor concentración de accidentes |

Las consultas incluyen:

- JOIN y LEFT JOIN.
- GROUP BY y HAVING.
- Subconsultas.
- Common Table Expressions (CTE).
- Funciones de agregación.
- Funciones de ventana.
- RANK y DENSE_RANK.
- LAG.
- FILTER.
- CASE.
- COALESCE y NULLIF.
- GENERATE_SERIES.
- Promedios móviles y acumulados.

Los cálculos se realizaron en PostgreSQL.
Python se utilizó para representar gráficamente los
resultados de las consultas.

[Consultar código SQL](sql/10_consultas_avanzadas.sql)

[Consultar resultados completos](docs/resultados_consultas.txt)

## 11. Resultados del análisis

### 11.1. Resumen general

| Indicador | Resultado |
|---|---:|
| Accidentes registrados | 91,317 |
| Personas lesionadas reportadas | 54,030 |
| Personas fallecidas reportadas | 268 |
| Peatones lesionados | 9,616 |
| Ciclistas lesionados | 5,149 |
| Automovilistas lesionados | 37,429 |
| Promedio diario de accidentes | 249.50 |

La suma de lesionados por categorías no coincide
exactamente con el total reportado por la fuente.
Estas discrepancias fueron identificadas y conservadas.

### 11.2. Evolución mensual

![Accidentes mensuales](docs/graficas/01_accidentes_mensuales.png)

La frecuencia de accidentes presenta fluctuaciones
durante el año.

El análisis mensual permite identificar periodos de mayor
concentración, aunque las comparaciones deben considerar
que los meses tienen distintas cantidades de días.

### 11.3. Horarios de mayor frecuencia

![Accidentes por hora](docs/graficas/02_accidentes_por_hora.png)

La frecuencia de accidentes varía a lo largo del día.

Las diferencias pueden relacionarse con patrones de
movilidad urbana, pero el conjunto de datos no contiene
información suficiente sobre la exposición al tránsito
para establecer una relación causal.

### 11.4. Accidentes por día de la semana

![Accidentes por día](docs/graficas/03_dias_semana.png)

La comparación de promedios diarios permite considerar
las diferencias en el número de ocurrencias de cada
día de la semana durante el periodo estudiado.

### 11.5. Distribución geográfica

![Accidentes por distrito](docs/graficas/04_accidentes_distrito.png)

Los accidentes sin distrito registrado se mantienen
como una categoría independiente.

La distribución geográfica describe la frecuencia
de accidentes reportados, pero no constituye una
medida directa del riesgo vial de cada distrito.

### 11.6. Factores contribuyentes

![Factores contribuyentes](docs/graficas/05_factores_contribuyentes.png)

Se analizaron los factores registrados contando
accidentes distintos para evitar duplicar un accidente
cuando el mismo factor aparece en varias posiciones.

Los factores no especificados se excluyeron de la
clasificación de factores concretos.

La frecuencia de un factor no implica que sea la causa
exclusiva del accidente.

### 11.7. Gravedad según tipo de vehículo

![Gravedad por vehículo](docs/graficas/06_gravedad_tipo_vehiculo.png)

Se definió un accidente con víctimas como aquel que
presenta al menos una persona lesionada o fallecida.

Para cada categoría vehicular se calculó la proporción
de accidentes con víctimas entre los accidentes
registrados que incluyen esa categoría.

Se consideraron categorías con al menos 100 accidentes.

Este indicador no mide la probabilidad de sufrir un
accidente al utilizar un determinado tipo de vehículo.

### 11.8. Posiciones vehiculares y gravedad

![Vehículos y gravedad](docs/graficas/07_vehiculos_y_gravedad.png)

A partir de dos posiciones vehiculares registradas,
se observa un incremento en el promedio de lesionados
conforme aumenta la cantidad de posiciones.

La categoría de cero posiciones representa accidentes
sin información vehicular registrada, no necesariamente
accidentes sin vehículos involucrados.

### 11.9. Promedio móvil

![Promedio móvil](docs/graficas/08_promedio_movil.png)

Se calculó un promedio móvil de siete días para
suavizar las fluctuaciones diarias e identificar
patrones temporales.

La consulta considera los 366 días de 2024,
incluyendo fechas sin accidentes si las hubiera.

## 12. API REST

Se implementó una API REST mediante FastAPI y Psycopg.

La API contiene 32 endpoints:

- 2 endpoints generales.
- 30 endpoints CRUD distribuidos entre seis tablas.

### Operaciones generales

| Método | Ruta | Función |
|---|---|---|
| GET | / | Información general de la API |
| GET | /estado | Verificación de conexión |
| GET | /docs | Documentación interactiva Swagger UI |

La ruta /docs es proporcionada automáticamente por
FastAPI y no forma parte de los 32 endpoints propios.

### Operaciones CRUD

Para las tablas con llave primaria simple:

| Método | Ruta | Operación |
|---|---|---|
| GET | /tabla/ | Listar registros |
| POST | /tabla/ | Crear registro |
| GET | /tabla/{id} | Consultar registro |
| PATCH | /tabla/{id} | Actualizar registro |
| DELETE | /tabla/{id} | Eliminar registro |

Las tablas disponibles son:

- distritos
- ubicaciones
- accidentes
- tipos_vehiculo
- factores_contribuyentes
- vehiculos_involucrados

Para vehiculos_involucrados, las operaciones individuales
utilizan la llave primaria compuesta:

/vehiculos_involucrados/{collision_id}/{posicion}

### Paginación

Los endpoints de listado aceptan los parámetros
limite y offset.

Ejemplo:

GET /accidentes/?limite=20&offset=0

El límite máximo permitido es de 500 registros por solicitud.

### Manejo de errores

| Código HTTP | Significado |
|---|---|
| 200 | Operación exitosa |
| 201 | Registro creado |
| 404 | Registro no encontrado |
| 409 | Conflicto de integridad |
| 422 | Datos inválidos |
| 503 | Error de disponibilidad de PostgreSQL |

La API utiliza consultas parametrizadas y una lista
definida de tablas y atributos permitidos.

Las restricciones declarativas de PostgreSQL
constituyen una capa adicional de validación.

## 13. Pruebas de funcionamiento

Se desarrolló un programa automático de pruebas que
verifica las operaciones CRUD sobre las seis tablas.

| Tabla | CREATE | READ | UPDATE | DELETE |
|---|---|---|---|---|
| distritos | OK | OK | OK | OK |
| ubicaciones | OK | OK | OK | OK |
| accidentes | OK | OK | OK | OK |
| tipos_vehiculo | OK | OK | OK | OK |
| factores_contribuyentes | OK | OK | OK | OK |
| vehiculos_involucrados | OK | OK | OK | OK |

También se verificaron:

- Conexión con PostgreSQL.
- Paginación.
- Restricciones UNIQUE.
- Restricciones FOREIGN KEY.
- Restricciones CHECK.
- Manejo de registros inexistentes.
- Llaves primarias compuestas.
- Eliminación de registros ficticios.
- Conservación de cantidades originales.

### Resultado final

| Indicador | Resultado |
|---|---:|
| Pruebas exitosas | 46 |
| Pruebas fallidas | 0 |
| Total de pruebas | 46 |
| Tasa de éxito | 100 % |

Los registros ficticios fueron eliminados al finalizar
las pruebas.

Posteriormente se repitió la validación mediante
EXCEPT ALL y no se detectaron diferencias respecto
de los datos limpios.

[Evidencia de las pruebas](docs/resultados_api.txt)

## 14. Instalación y reproducibilidad

### Requisitos

- Docker.
- Docker Compose.
- Python.
- Git.
- curl.

El proyecto fue desarrollado utilizando GitHub Codespaces,
PostgreSQL 16 y Python 3.14.

Los siguientes pasos corresponden a una instalación nueva,
no a una base de datos que ya contiene el esquema cargado.

### Paso 1. Configurar el entorno

Desde la raíz del repositorio:

```bash
mkdir -p data
cp .env.example .env
```

Editar .env y establecer una contraseña propia
para POSTGRES_PASSWORD.

No publicar este archivo en GitHub.

### Paso 2. Descargar los datos

```bash
curl --fail --location --retry 3 --get \
  'https://data.cityofnewyork.us/resource/h9gi-nx95.csv' \
  --data-urlencode "\$where=crash_date >= '2024-01-01T00:00:00' AND crash_date < '2025-01-01T00:00:00'" \
  --data-urlencode '$limit=500000' \
  --data-urlencode '$order=collision_id ASC' \
  --output data/choques_2024.csv
```

La fuente pública puede recibir actualizaciones.
Por tanto, las cantidades obtenidas en una descarga
posterior podrían ser diferentes.

### Paso 3. Iniciar PostgreSQL

```bash
docker compose up -d
```

Verificar el contenedor:

```bash
docker ps
```

Comprobar que PostgreSQL acepta conexiones:

```bash
docker exec postgres-choques pg_isready -U postgres -d choques_nyc
```

### Paso 4. Ejecutar los scripts SQL

Ejecutar los diez scripts en orden numérico.

```bash
set -e

for archivo in sql/[0-9][0-9]_*.sql; do
    echo "Ejecutando $archivo"

    docker exec -i postgres-choques \
        psql -U postgres \
        -d choques_nyc \
        -v ON_ERROR_STOP=1 \
        -P pager=off < "$archivo"
done
```

Los scripts realizan la carga inicial, limpieza,
normalización, validación y análisis.

El esquema definitivo debe encontrarse vacío antes
de ejecutar los scripts de creación y carga.

### Paso 5. Instalar las dependencias de Python

```bash
python -m venv .venv
source .venv/bin/activate
pip install -r api/requirements.txt
```

### Paso 6. Ejecutar la API

```bash
uvicorn api.main:app --host 0.0.0.0 --port 8000 --reload
```

En una instalación local, acceder a:

http://localhost:8000/docs

En GitHub Codespaces, abrir el puerto 8000 desde
la sección Ports y agregar /docs a la dirección.

Mantener el puerto como privado.

### Paso 7. Ejecutar las pruebas

Abrir una segunda terminal sin detener Uvicorn.

```bash
source .venv/bin/activate
python api/pruebas.py
```

El programa de pruebas utiliza como referencia las
cantidades de registros de la extracción original.

Si la fuente fue actualizada, deberán revisarse
estas cantidades antes de interpretar las pruebas.

### Paso 8. Generar las gráficas

```bash
python -m api.generar_graficas
```

Las imágenes se almacenarán en:

docs/graficas/

## 15. Seguridad e integridad

El sistema utiliza:

- Variables de entorno para la contraseña.
- Consultas SQL parametrizadas.
- Validación de atributos permitidos.
- Llaves primarias y foráneas.
- Restricciones UNIQUE, CHECK y NOT NULL.
- Transacciones de PostgreSQL.
- Manejo de excepciones.
- Exclusión de credenciales del repositorio.

La API fue desarrollada con fines académicos.

Actualmente utiliza el usuario postgres y no incluye
autenticación ni autorización por roles.

Por tanto, no debe exponerse públicamente como
un sistema de producción.

Una implementación futura debería utilizar usuarios
con privilegios mínimos y controles de acceso.

## 16. Limitaciones

- La fuente contiene información faltante.
- Existen discrepancias entre los totales de víctimas
  y sus categorías.
- No todos los accidentes tienen distrito registrado.
- Los factores registrados no establecen necesariamente
  relaciones causales.
- No se dispone de información sobre exposición al tránsito.
- Las posiciones vehiculares no identifican vehículos
  individuales mediante matrícula.
- Las categorías pueden conservar variantes semánticas
  después de la estandarización textual.
- El análisis corresponde únicamente al año 2024.
- La normalización depende de las reglas semánticas
  identificadas.
- La fuente pública puede cambiar con el tiempo.

## 17. Conclusiones

Se implementó un sistema relacional compuesto por seis
tablas normalizadas que permiten almacenar y analizar
91,317 accidentes y 172,165 posiciones vehiculares.

La normalización permitió eliminar 28,245 repeticiones
de información geográfica y establecer restricciones
de integridad entre las entidades.

Las pruebas de reconstrucción demostraron la conservación
de los atributos comparados en el conjunto de datos limpio.

Las consultas avanzadas permitieron estudiar patrones
temporales, geográficos y vehiculares, mientras que las
gráficas facilitaron la interpretación de los resultados.

La API REST permite consultar y administrar las seis
tablas mediante operaciones CRUD.

Finalmente, las 46 pruebas automáticas exitosas
proporcionan evidencia del funcionamiento del sistema
y del cumplimiento de las restricciones evaluadas.

## 18. Referencias

- NYC Open Data. Motor Vehicle Collisions - Crashes.
  https://data.cityofnewyork.us/d/h9gi-nx95

- PostgreSQL Documentation.
  https://www.postgresql.org/docs/16/

- FastAPI Documentation.
  https://fastapi.tiangolo.com/

- Psycopg Documentation.
  https://www.psycopg.org/psycopg3/docs/

- Docker Documentation.
  https://docs.docker.com/

- Matplotlib Documentation.
  https://matplotlib.org/stable/

- Mermaid Documentation.
  https://mermaid.js.org/
