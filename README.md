# Accidentes vehiculares en Nueva York, 2024
Isabel Luna Santos 218674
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

# 19. Información complementaria del conjunto de datos

## 19.1. Procedencia y actualización

El conjunto de datos Motor Vehicle Collisions - Crashes
es proporcionado por el Departamento de Policía de
Nueva York (NYPD) a través de NYC Open Data.

De acuerdo con los metadatos oficiales, la frecuencia
de actualización es diaria y automatizada.

Cada registro representa un accidente vehicular
reportado a las autoridades.

Para este proyecto se realizó una extracción delimitada
al periodo comprendido entre el 1 de enero y el
31 de diciembre de 2024.

Fuente oficial:
https://data.cityofnewyork.us/d/h9gi-nx95

## 19.2. Clasificación de los atributos originales

Los 29 atributos originales se clasificaron de acuerdo
con su naturaleza semántica, independientemente del
tipo de almacenamiento utilizado en el archivo CSV.

| Variable | Clasificación | Cantidad |
|---|---|---:|
| collision_id | Identificador nominal | 1 |
| crash_date | Temporal | 1 |
| crash_time | Temporal | 1 |
| borough | Cualitativa nominal | 1 |
| zip_code | Cualitativa nominal | 1 |
| latitude | Cuantitativa continua | 1 |
| longitude | Cuantitativa continua | 1 |
| location | Representación geográfica textual | 1 |
| on_street_name | Texto descriptivo | 1 |
| off_street_name | Texto descriptivo | 1 |
| cross_street_name | Texto descriptivo | 1 |
| number_of_persons_injured | Cuantitativa discreta | 1 |
| number_of_persons_killed | Cuantitativa discreta | 1 |
| number_of_pedestrians_injured | Cuantitativa discreta | 1 |
| number_of_pedestrians_killed | Cuantitativa discreta | 1 |
| number_of_cyclist_injured | Cuantitativa discreta | 1 |
| number_of_cyclist_killed | Cuantitativa discreta | 1 |
| number_of_motorist_injured | Cuantitativa discreta | 1 |
| number_of_motorist_killed | Cuantitativa discreta | 1 |
| contributing_factor_vehicle_1 a 5 | Cualitativa nominal | 5 |
| Columnas de tipo de vehículo 1 a 5 | Cualitativa nominal | 5 |
| Total | | 29 |

El código postal no se considera una variable
cuantitativa, puesto que sus operaciones aritméticas
no tienen una interpretación significativa.

De manera análoga, collision_id representa un
identificador y no una magnitud numérica.

## 19.3. Resultados específicos del análisis exploratorio

| Indicador | Resultado |
|---|---:|
| Registros | 91,317 |
| Atributos | 29 |
| Identificadores únicos | 91,317 |
| Registros duplicados | 0 |
| Identificadores nulos | 0 |
| Fechas distintas | 366 |
| Horas distintas | 1,440 |
| Códigos postales distintos | 206 |
| Distritos distintos | 5 |
| Registros con coordenadas antes de limpiar | 84,226 |
| Registros sin coordenadas antes de limpiar | 7,091 |
| Categorías originales del primer vehículo | 400 |
| Factores distintos del primer vehículo | 56 |
| Máximo de lesionados por accidente | 17 |
| Promedio de lesionados por accidente | 0.5917 |

La unicidad y completitud de collision_id respaldan
su elección como identificador del accidente.

Los 366 valores distintos de fecha confirman que
la extracción contiene registros de todos los días
del año 2024.

### Valores faltantes

| Atributo | Valores faltantes | Porcentaje |
|---|---:|---:|
| vehicle_type_code_5 | 90,658 | 99.28 % |
| vehicle_type_code_4 | 89,262 | 97.75 % |
| vehicle_type_code_3 | 83,757 | 91.72 % |
| off_street_name | 65,429 | 71.65 % |
| cross_street_name | 44,160 | 48.36 % |
| vehicle_type_code2 | 30,898 | 33.84 % |
| zip_code | 26,100 | 28.58 % |
| borough | 26,056 | 28.53 % |
| latitude | 7,091 | 7.77 % |
| longitude | 7,091 | 7.77 % |
| vehicle_type_code1 | 1,574 | 1.72 % |

Los valores faltantes en las posiciones vehiculares
superiores no representan necesariamente errores,
puesto que muchos accidentes tienen menos de cinco
vehículos registrados.

Por ello, no se eliminaron registros únicamente por
presentar valores nulos.

### Problemas de calidad identificados

- Existencia de 528 pares de coordenadas iguales a cero.
- Categorías vehiculares con diferencias de capitalización.
- Abreviaturas y variantes textuales.
- Información geográfica redundante.
- Grupos repetidos de atributos vehiculares.
- Discrepancias en los totales de víctimas.
- Posiciones vehiculares con información parcial.

Por ejemplo, se identificaron variantes como:

| Variantes originales | Categoría estandarizada |
|---|---|
| Fire truck, FIRE TRUCK, Fire Truck | FIRE TRUCK |
| School Bus, SCHOOL BUS, School bus | SCHOOL BUS |
| Ambulance, AMBULANCE, ambulance | AMBULANCE |
| Tow Truck, TOW TRUCK, Tow truck | TOW TRUCK |

El proceso de estandarización redujo las categorías
distintas del primer vehículo de 400 a 312,
una reducción del 22 %.

No se realizaron fusiones semánticas ambiguas cuando
no existía evidencia suficiente para determinar
que dos categorías representaban el mismo concepto.

## 19.4. Consideraciones éticas y posibles sesgos

Aunque los datos son públicos, su utilización debe
considerar las limitaciones de representatividad
y calidad de la fuente.

### Sesgo de registro

El conjunto contiene accidentes reportados a las
autoridades. Los accidentes no reportados quedan
fuera del análisis.

Por ello, las frecuencias observadas no representan
necesariamente la totalidad de accidentes ocurridos.

### Sesgo geográfico

El 28.53 % de los accidentes no tiene un distrito
registrado.

La ausencia de información geográfica podría no
distribuirse uniformemente entre los accidentes.

Las comparaciones entre distritos deben interpretarse
considerando esta limitación.

### Sesgo de clasificación

Los tipos vehiculares y factores contribuyentes
dependen de la información recopilada durante
el registro del accidente.

Las abreviaturas, errores textuales y diferencias
de clasificación pueden afectar los resultados
de las consultas.

### Asociación y causalidad

Los factores contribuyentes registrados permiten
estudiar asociaciones estadísticas.

Sin embargo, no constituyen por sí mismos una
demostración de causalidad ni permiten atribuir
responsabilidad legal a los involucrados.

### Exposición al tránsito

El conjunto no contiene mediciones suficientes
del número de vehículos en circulación, kilómetros
recorridos o volumen de tránsito.

Por tanto, una mayor frecuencia de accidentes no
implica necesariamente un mayor riesgo individual.

### Privacidad y uso responsable

El proyecto no busca identificar a las personas
involucradas ni vincular los accidentes con
información personal externa.

Los resultados se presentan principalmente de
forma agregada.

### Conservación de información

Se conservaron las discrepancias originales entre
las cantidades de víctimas para evitar introducir
correcciones arbitrarias.

Las decisiones de limpieza y transformación se
documentaron mediante scripts SQL reproducibles.

# 20. Descripción de los scripts SQL

| Script | Descripción |
|---|---|
| 01_staging.sql | Crea el esquema y la tabla de preparación para recibir los datos originales. |
| 02_carga_inicial.sql | Importa el archivo CSV mediante COPY y verifica la cantidad de registros. |
| 03_analisis_exploratorio.sql | Analiza cardinalidades, distribuciones, valores faltantes, duplicados y estadísticas descriptivas. |
| 04_diagnostico.sql | Examina identificadores, coordenadas, inconsistencias de víctimas y grupos vehiculares. |
| 05_limpieza.sql | Convierte tipos de datos, estandariza categorías y corrige representaciones inválidas. |
| 06_transformacion_vehiculos.sql | Convierte los grupos repetidos de atributos vehiculares en filas. |
| 07_esquema_normalizado.sql | Crea las seis entidades definitivas, restricciones e índices. |
| 08_carga_normalizada.sql | Transfiere la información limpia al esquema normalizado. |
| 09_validacion_normalizacion.sql | Reconstruye y compara la información mediante vistas y EXCEPT ALL. |
| 10_consultas_avanzadas.sql | Ejecuta las consultas analíticas sobre el esquema definitivo. |

La limpieza, transformación, normalización y análisis
de los datos se realizaron mediante SQL.

Python se utilizó para implementar la API REST,
automatizar las pruebas y generar visualizaciones.

# 21. Dependencias funcionales y multivaluadas

Las principales dependencias funcionales del modelo
definitivo son:

- distrito_id → nombre_distrito
- nombre_distrito → distrito_id
- tipo_id → nombre_tipo
- nombre_tipo → tipo_id
- factor_id → nombre_factor
- nombre_factor → factor_id
- ubicacion_id → atributos_geograficos
- collision_id → fecha, hora, ubicacion_id, victimas
- (collision_id, posicion) → tipo_id, factor_id

La separación de accidentes y posiciones vehiculares
elimina dependencias parciales presentes en una
relación intermedia que combina ambas entidades.

La separación de los catálogos evita almacenar
repetidamente las descripciones de distritos,
tipos vehiculares y factores contribuyentes.

Bajo las dependencias funcionales identificadas,
los determinantes de las dependencias no triviales
son superllaves en sus relaciones correspondientes.

Respecto de las dependencias multivaluadas, los
tipos vehiculares y los factores contribuyentes
no se consideran conjuntos independientes
para un mismo accidente.

La posición vehicular conserva la asociación entre
cada tipo registrado y su factor correspondiente.

No se identificaron dependencias multivaluadas
no triviales adicionales que requieran una
descomposición independiente.

Por tanto, bajo las reglas semánticas consideradas,
el modelo satisface BCNF y 4NF.

La demostración detallada y los supuestos del
modelo se encuentran en:

[Documento de normalización](docs/normalizacion.md)

# 22. Principales hallazgos cuantitativos

## 22.1. Frecuencia mensual

Mayo presentó la mayor cantidad de accidentes,
con 8,196 registros.

Febrero presentó la menor cantidad, con 6,841.

La diferencia entre ambos meses fue de 1,355 accidentes.

Las comparaciones mensuales deben considerar la
diferente duración de los meses.

## 22.2. Distribución horaria

| Intervalo horario | Accidentes | Porcentaje |
|---|---:|---:|
| 16:00-16:59 | 5,680 | 6.22 % |
| 17:00-17:59 | 5,645 | 6.18 % |
| 14:00-14:59 | 5,259 | 5.76 % |
| 15:00-15:59 | 5,257 | 5.76 % |
| 03:00-03:59 | 1,579 | 1.73 % |

La mayor frecuencia se observó entre las 16:00
y las 16:59 horas.

La menor frecuencia se observó entre las 03:00
y las 03:59 horas.

## 22.3. Distribución semanal

| Día | Accidentes | Promedio diario |
|---|---:|---:|
| Lunes | 13,120 | 247.55 |
| Martes | 13,270 | 250.38 |
| Miércoles | 12,925 | 248.56 |
| Jueves | 13,135 | 252.60 |
| Viernes | 14,064 | 270.46 |
| Sábado | 12,665 | 243.56 |
| Domingo | 12,138 | 233.42 |

El viernes presentó el mayor promedio diario,
mientras que el domingo presentó el menor.

## 22.4. Distribución geográfica

| Distrito | Accidentes |
|---|---:|
| Sin distrito registrado | 26,056 |
| Brooklyn | 22,792 |
| Queens | 17,820 |
| Manhattan | 11,912 |
| Bronx | 10,039 |
| Staten Island | 2,698 |

Brooklyn presentó la mayor frecuencia entre los
accidentes cuyo distrito fue identificado.

## 22.5. Factores contribuyentes

| Factor | Accidentes distintos | Porcentaje |
|---|---:|---:|
| Distracción del conductor | 23,676 | 25.93 % |
| No ceder el paso | 6,690 | 7.33 % |
| Seguir demasiado cerca | 6,213 | 6.80 % |
| Uso incorrecto del carril o adelantamiento | 4,189 | 4.59 % |
| Velocidad insegura | 3,928 | 4.30 % |

La distracción del conductor fue el factor específico
registrado con mayor frecuencia.

Un accidente puede tener varios factores asociados,
por lo que estos porcentajes no constituyen
categorías mutuamente excluyentes.

## 22.6. Gravedad y categorías vehiculares

| Tipo | Accidentes | Porcentaje con víctimas |
|---|---:|---:|
| E-SCOOTER | 1,453 | 86.65 % |
| BIKE | 5,501 | 85.33 % |
| E-BIKE | 1,736 | 83.70 % |
| MOTORCYCLE | 1,889 | 74.06 % |
| SEDAN | 53,066 | 40.88 % |

Los accidentes registrados que involucran ciertos
vehículos de dos ruedas presentan una elevada
proporción de accidentes con víctimas.

Estos porcentajes corresponden exclusivamente
a accidentes registrados que incluyen cada
categoría vehicular.

No representan probabilidades de sufrir accidentes
entre todos los usuarios de dichos vehículos.

## 22.7. Posiciones vehiculares y gravedad

| Posiciones registradas | Promedio de lesionados |
|---:|---:|
| 0 | 0.8716 |
| 1 | 0.5908 |
| 2 | 0.5450 |
| 3 | 0.8721 |
| 4 | 0.9927 |
| 5 | 1.2932 |

Entre los accidentes con dos a cinco posiciones
vehiculares registradas, el promedio de lesionados
aumenta conforme aumenta el número de posiciones.

Este resultado describe una asociación observada
y no demuestra una relación causal.

Los accidentes con cero posiciones registradas
constituyen una categoría con información vehicular
ausente.

## 22.8. Conclusión del análisis

Los resultados permiten identificar patrones
temporales, geográficos y vehiculares dentro
de los accidentes reportados en Nueva York
durante 2024.

La estructura normalizada permite obtener estos
resultados mediante consultas reproducibles,
evitando duplicaciones incorrectas derivadas
de las relaciones uno a muchos.

Las limitaciones de la fuente impiden interpretar
las frecuencias como medidas directas de riesgo
o establecer conclusiones causales.

Los resultados completos se encuentran en:

[Análisis exploratorio](docs/resultados_exploratorios.txt)

[Consultas avanzadas](docs/resultados_consultas.txt)
## 23. Verificación experimental de reproducibilidad

Para comprobar la reproducibilidad del proyecto se creó
una segunda instancia independiente de PostgreSQL 16
mediante Docker.

La base de datos original permaneció disponible durante
todo el procedimiento.

### 23.1. Configuración del entorno de prueba

| Componente | Sistema original | Sistema de prueba |
|---|---|---|
| Contenedor | postgres-choques | postgres-replica |
| Puerto PostgreSQL | 5432 | 5433 |
| Puerto FastAPI | 8000 | 8001 |
| Base de datos | choques_nyc | choques_nyc |

La segunda instancia comenzó sin las tablas del proyecto.

Se utilizó el mismo archivo CSV de la extracción original
para evitar diferencias derivadas de actualizaciones
posteriores de la fuente pública.

### 23.2. Reconstrucción mediante SQL

Se ejecutaron los diez scripts SQL en orden numérico,
utilizando ON_ERROR_STOP para detener el procedimiento
en caso de encontrar errores.

Durante la primera ejecución se identificó un error
de sintaxis al final del script 05_limpieza.sql.

El error fue corregido y se verificó nuevamente la
ejecución del script antes de continuar.

Finalmente, los diez scripts se ejecutaron correctamente.

| Script | Resultado |
|---|---|
| 01_staging.sql | Exitoso |
| 02_carga_inicial.sql | Exitoso |
| 03_analisis_exploratorio.sql | Exitoso |
| 04_diagnostico.sql | Exitoso |
| 05_limpieza.sql | Exitoso |
| 06_transformacion_vehiculos.sql | Exitoso |
| 07_esquema_normalizado.sql | Exitoso |
| 08_carga_normalizada.sql | Exitoso |
| 09_validacion_normalizacion.sql | Exitoso |
| 10_consultas_avanzadas.sql | Exitoso |

### 23.3. Comparación de cantidades

| Tabla | Original | Replica |
|---|---:|---:|
| distritos | 5 | 5 |
| ubicaciones | 63072 | 63072 |
| accidentes | 91317 | 91317 |
| tipos_vehiculo | 482 | 482 |
| factores_contribuyentes | 56 | 56 |
| vehiculos_involucrados | 172165 | 172165 |
| Total | 327097 | 327097 |

Las seis tablas presentaron exactamente las mismas
cantidades de registros que la implementación original.

### 23.4. Comparación de resultados analíticos

Los archivos de resultados de las consultas avanzadas
fueron comparados utilizando el comando diff.

No se encontraron diferencias entre los archivos.

Esto proporciona evidencia de que las consultas
produjeron los mismos resultados en ambas instancias.

### 23.5. Configuración flexible de la API

La conexión con PostgreSQL puede configurarse mediante
las siguientes variables de entorno:

| Variable | Valor predeterminado |
|---|---|
| POSTGRES_HOST | 127.0.0.1 |
| POSTGRES_PORT | 5432 |
| POSTGRES_DB | choques_nyc |
| POSTGRES_USER | postgres |
| POSTGRES_PASSWORD | Sin valor predeterminado |
| API_BASE_URL | http://127.0.0.1:8000 |

POSTGRES_PASSWORD debe definirse en el archivo .env
o en el entorno de ejecución.

API_BASE_URL permite seleccionar el servidor al que
se conecta el programa de pruebas automáticas.

Para ejecutar una segunda API conectada a PostgreSQL
en el puerto 5433 se utilizó:

```bash
POSTGRES_PORT=5433 uvicorn api.main:app --host 127.0.0.1 --port 8001
```

Las pruebas automáticas se ejecutaron mediante:

```bash
API_BASE_URL=http://127.0.0.1:8001 python api/pruebas.py
```

### 23.6. Pruebas automáticas sobre la replica

| Indicador | Resultado |
|---|---:|
| Pruebas exitosas | 46 |
| Pruebas fallidas | 0 |
| Total de pruebas | 46 |
| Tasa de éxito | 100 % |

Se verificaron las operaciones CRUD de las seis tablas,
la paginación, la conexión con PostgreSQL y el
cumplimiento de las restricciones evaluadas.

Los registros ficticios utilizados durante las pruebas
fueron eliminados posteriormente.

### 23.7. Validación final de integridad

Después de las pruebas se ejecutó nuevamente el script
de validación de la normalización.

| Verificación | Diferencias |
|---|---:|
| Accidentes faltantes o modificados | 0 |
| Accidentes adicionales o modificados | 0 |
| Vehículos faltantes o modificados | 0 |
| Vehículos adicionales o modificados | 0 |
| Ubicaciones con distrito inexistente | 0 |
| Vehículos con factor inexistente | 0 |
| Vehículos con tipo inexistente | 0 |
| Accidentes sin ubicación | 0 |
| Vehículos sin accidente | 0 |

Los resultados muestran que las operaciones de prueba
no alteraron los atributos originales comparados.

### 23.8. Evidencias

- [Conteo final de registros](docs/replicabilidad/conteo_final.txt)
- [Validación de la normalización](docs/replicabilidad/09_validacion_normalizacion.txt)
- [Consultas avanzadas reproducidas](docs/replicabilidad/10_consultas_avanzadas.txt)
- [Pruebas automáticas de la API](docs/replicabilidad/resultados_api.txt)
- [Validación posterior a las pruebas](docs/replicabilidad/validacion_final.txt)

### 23.9. Alcance de la verificación

La prueba demuestra que los scripts SQL permiten
reconstruir el sistema en una instancia independiente
de PostgreSQL utilizando el mismo conjunto de datos.

También demuestra que la API puede conectarse a la
instancia reconstruida y superar las 46 pruebas
automáticas implementadas.

La prueba se realizó dentro del mismo GitHub Codespace,
utilizando el archivo CSV y el entorno de Python existentes.

Por tanto, no constituye una verificación integral
desde un repositorio recién clonado en otra computadora.
## 24. Instalación con el conjunto de datos original

Para garantizar la reproducción exacta de los resultados,
el repositorio incluye una copia comprimida del conjunto
de datos utilizado durante el desarrollo.

Fuente: NYC Open Data - Motor Vehicle Collisions - Crashes.

https://data.cityofnewyork.us/d/h9gi-nx95

Condiciones de uso:

https://data.cityofnewyork.us/stories/s/Terms-of-Use/k9k7-3cje/

### 24.1. Clonar el repositorio

```bash
git clone https://github.com/proyecto-fina-bases/choquesEnNyc.git
cd choquesEnNyc
```

Si se utiliza GitHub Codespaces directamente desde
el repositorio, no es necesario ejecutar este paso.

### 24.2. Recuperar el conjunto de datos original

```bash
gzip -dk data/choques_2024.csv.gz
```

### 24.3. Verificar la integridad del archivo

```bash
sha256sum -c docs/dataset_sha256.txt
```

El resultado esperado es:

```text
data/choques_2024.csv: OK
```

El archivo contiene los 91317 registros de accidentes
utilizados en el proyecto.

Se recomienda utilizar esta copia para reproducir
exactamente los resultados documentados.

### 24.4. Continuar la instalación

Seguir las instrucciones de la sección 14, omitiendo
el paso 2 de descarga de datos, puesto que el archivo
CSV ya fue recuperado.

La descarga directa desde NYC Open Data se conserva
como método alternativo para obtener datos actualizados.

La copia comprimida permite reproducir los resultados
sin depender de modificaciones posteriores de la fuente.
