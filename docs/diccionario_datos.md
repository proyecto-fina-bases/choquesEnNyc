# Diccionario de datos

## Accidentes vehiculares en Nueva York, 2024

### Información general

- Sistema gestor: PostgreSQL 16.
- Base de datos: choques_nyc.
- Esquema definitivo: nyc.
- Esquema de preparación de datos: staging.
- Periodo de estudio: enero a diciembre de 2024.
- Accidentes registrados: 91,317.
- Posiciones vehiculares registradas: 172,165.
- Entidades del esquema normalizado: 6.

### Abreviaturas

- PK: llave primaria.
- FK: llave foránea.
- UK: restricción de unicidad.
- NN: NOT NULL.
- NULL: información ausente o desconocida.

---

## 1. Tabla: nyc.distritos

Catálogo de los cinco distritos de Nueva York.

Cantidad de registros: 5.

| Atributo | Tipo de dato | Restricciones | Descripción |
|---|---|---|---|
| distrito_id | INTEGER | PK, IDENTITY | Identificador del distrito. |
| nombre | TEXT | NN, UK, CHECK | Nombre del distrito. |

Valores registrados:

- BRONX
- BROOKLYN
- MANHATTAN
- QUEENS
- STATEN ISLAND

---

## 2. Tabla: nyc.ubicaciones

Almacena las combinaciones distintas de información
geográfica reportada en los accidentes.

Cantidad de registros: 63,072.

| Atributo | Tipo de dato | Restricciones | Descripción |
|---|---|---|---|
| ubicacion_id | INTEGER | PK, IDENTITY | Identificador de la combinación geográfica. |
| distrito_id | INTEGER | FK, NULL permitido | Distrito asociado. |
| codigo_postal | TEXT | NULL permitido | Código postal reportado. |
| latitud | NUMERIC | CHECK, NULL permitido | Coordenada de latitud. |
| longitud | NUMERIC | CHECK, NULL permitido | Coordenada de longitud. |
| calle_principal | TEXT | NULL permitido | Calle principal registrada. |
| calle_alternativa | TEXT | NULL permitido | Calle alternativa registrada. |
| calle_transversal | TEXT | NULL permitido | Calle transversal registrada. |

### Restricciones adicionales

- La latitud debe pertenecer al intervalo [-90, 90].
- La longitud debe pertenecer al intervalo [-180, 180].
- Las coordenadas deben estar ambas presentes o ambas ausentes.
- La combinación completa de atributos geográficos es única,
  mediante UNIQUE NULLS NOT DISTINCT.
- Un distrito desconocido se representa mediante NULL.

Una ubicación representa una combinación de información
geográfica registrada, no necesariamente un lugar físico único.

---

## 3. Tabla: nyc.accidentes

Entidad principal del sistema. Contiene la información
temporal, geográfica y de víctimas de cada accidente.

Cantidad de registros: 91,317.

| Atributo | Tipo de dato | Restricciones | Descripción |
|---|---|---|---|
| collision_id | TEXT | PK, CHECK | Identificador original del accidente. |
| fecha | DATE | NN | Fecha del accidente. |
| hora | TIME | NN | Hora registrada del accidente. |
| ubicacion_id | INTEGER | FK, NN | Ubicación asociada. |
| personas_lesionadas | INTEGER | NN, CHECK | Total de personas lesionadas reportadas. |
| personas_fallecidas | INTEGER | NN, CHECK | Total de personas fallecidas reportadas. |
| peatones_lesionados | INTEGER | NN, CHECK | Peatones lesionados. |
| peatones_fallecidos | INTEGER | NN, CHECK | Peatones fallecidos. |
| ciclistas_lesionados | INTEGER | NN, CHECK | Ciclistas lesionados. |
| ciclistas_fallecidos | INTEGER | NN, CHECK | Ciclistas fallecidos. |
| automovilistas_lesionados | INTEGER | NN, CHECK | Automovilistas lesionados. |
| automovilistas_fallecidos | INTEGER | NN, CHECK | Automovilistas fallecidos. |

### Restricciones adicionales

- El identificador contiene 32 caracteres hexadecimales.
- Las cantidades de víctimas son enteros no negativos.
- Cada accidente debe tener una ubicación asociada.
- Se conservan las discrepancias originales entre los
  totales de víctimas y sus categorías.

---

## 4. Tabla: nyc.tipos_vehiculo

Catálogo de categorías vehiculares estandarizadas.

Cantidad de registros: 482.

| Atributo | Tipo de dato | Restricciones | Descripción |
|---|---|---|---|
| tipo_id | INTEGER | PK, IDENTITY | Identificador del tipo de vehículo. |
| nombre | TEXT | NN, UK, CHECK | Nombre estandarizado de la categoría vehicular. |

Los nombres fueron transformados a mayúsculas y se
eliminaron espacios innecesarios durante la limpieza.

---

## 5. Tabla: nyc.factores_contribuyentes

Catálogo de factores contribuyentes registrados.

Cantidad de registros: 56.

| Atributo | Tipo de dato | Restricciones | Descripción |
|---|---|---|---|
| factor_id | INTEGER | PK, IDENTITY | Identificador del factor. |
| nombre | TEXT | NN, UK, CHECK | Descripción del factor contribuyente. |

La categoría UNSPECIFIED se conserva porque representa
un valor registrado en la fuente original y es diferente
de la ausencia de información mediante NULL.

Los factores registrados no constituyen necesariamente
evidencia concluyente de causalidad.

---

## 6. Tabla: nyc.vehiculos_involucrados

Representa las posiciones vehiculares registradas
para cada accidente.

Cantidad de registros: 172,165.

| Atributo | Tipo de dato | Restricciones | Descripción |
|---|---|---|---|
| collision_id | TEXT | PK compuesta, FK, NN | Accidente asociado. |
| posicion | SMALLINT | PK compuesta, CHECK, NN | Posición del vehículo en los datos originales. |
| tipo_id | INTEGER | FK, NULL permitido | Tipo de vehículo registrado. |
| factor_id | INTEGER | FK, NULL permitido | Factor contribuyente asociado a la posición. |

### Restricciones adicionales

- La llave primaria es (collision_id, posicion).
- La posición debe pertenecer al intervalo [1, 5].
- Debe existir al menos un tipo o un factor registrado.
- La eliminación de un accidente elimina sus posiciones
  vehiculares mediante ON DELETE CASCADE.
- Una posición representa información vehicular registrada,
  no un vehículo identificado individualmente mediante
  matrícula o número de serie.

---

## 7. Relaciones entre entidades

| Tabla de origen | Llave foránea | Tabla referenciada |
|---|---|---|
| ubicaciones | distrito_id | distritos |
| accidentes | ubicacion_id | ubicaciones |
| vehiculos_involucrados | collision_id | accidentes |
| vehiculos_involucrados | tipo_id | tipos_vehiculo |
| vehiculos_involucrados | factor_id | factores_contribuyentes |

---

## 8. Índices adicionales

| Índice | Tabla | Atributo |
|---|---|---|
| idx_accidentes_fecha | accidentes | fecha |
| idx_accidentes_ubicacion | accidentes | ubicacion_id |
| idx_ubicaciones_distrito | ubicaciones | distrito_id |
| idx_vehiculos_tipo | vehiculos_involucrados | tipo_id |
| idx_vehiculos_factor | vehiculos_involucrados | factor_id |

Los índices facilitan las consultas temporales,
geográficas y las operaciones de unión entre tablas.

---

## 9. Tablas de preparación de datos

| Tabla | Registros | Función |
|---|---:|---|
| staging.choques_raw | 91,317 | Conservación de los datos originales. |
| staging.choques_limpios | 91,317 | Datos estandarizados y convertidos a tipos adecuados. |
| staging.vehiculos_limpios | 172,165 | Transformación de grupos repetidos en filas. |

---

## 10. Vistas

| Vista | Función |
|---|---|
| nyc.v_accidentes_detalle | Reconstruye la información temporal, geográfica y de víctimas. |
| nyc.v_vehiculos_detalle | Reconstruye los tipos y factores de cada posición vehicular. |

Estas vistas permiten comprobar la conservación de
información mediante operaciones EXCEPT ALL.
