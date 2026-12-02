# Normalización del esquema relacional

## Accidentes vehiculares en Nueva York, 2024

## 1. Descripción de la relación original

El conjunto de datos original contiene 91,317 registros
correspondientes a accidentes vehiculares y 29 atributos
que describen información temporal, geográfica, vehicular
y cantidades de víctimas.

La estructura original presenta grupos repetidos de atributos
para registrar hasta cinco posiciones de vehículos y sus
respectivos factores contribuyentes.

También presenta redundancia en la información geográfica
y distintas representaciones textuales de categorías
vehiculares.

El objetivo de la normalización es reducir la redundancia,
evitar anomalías de actualización y conservar la información
relevante mediante relaciones con restricciones de integridad.

## 2. Dependencias funcionales

Una dependencia funcional X → Y se cumple cuando dos
tuplas que coinciden en los atributos de X necesariamente
coinciden en los atributos de Y.

En la relación original, el identificador collision_id
determina los demás atributos del registro.

collision_id → fecha, hora, información geográfica,
cantidades de víctimas y atributos vehiculares.

Se verificó que los 91,317 identificadores son únicos
y que ninguno presenta valores nulos.

Después de transformar los grupos repetidos de vehículos,
se identifica la siguiente dependencia funcional:

(collision_id, posicion) → tipo_vehiculo, factor_contribuyente

La posición por sí sola no identifica un registro,
puesto que diferentes accidentes pueden tener vehículos
registrados en la misma posición.

El identificador del accidente tampoco determina una
única posición vehicular.

## 3. Primera forma normal (1NF)

Una relación está en primera forma normal cuando sus
atributos contienen valores atómicos dentro de los
dominios definidos.

La estructura original contiene cinco grupos de
atributos vehiculares:

- vehicle_type_code1
- vehicle_type_code2
- vehicle_type_code_3
- vehicle_type_code_4
- vehicle_type_code_5

Cada posición tiene asociado un factor contribuyente.

Aunque estos atributos pueden considerarse individualmente
atómicos, representan grupos repetidos que dificultan
el tratamiento uniforme de los vehículos.

Se transformaron estas columnas en filas mediante
CROSS JOIN LATERAL y VALUES.

La relación resultante es:

Vehiculos(
    collision_id,
    posicion,
    tipo_vehiculo,
    factor_contribuyente
)

Se conservaron todas las posiciones que contienen al menos
un tipo de vehículo o un factor contribuyente.

La transformación produjo 172,165 registros vehiculares.

## 4. Segunda forma normal (2NF)

Una relación está en segunda forma normal cuando está
en primera forma normal y ningún atributo no primo
depende funcionalmente de una parte propia de alguna
llave candidata.

Considérese una relación intermedia que combina
accidentes y vehículos:

R(collision_id, posicion, fecha, hora,
  ubicacion, victimas, tipo_vehiculo, factor)

Para las posiciones vehiculares registradas,
una llave candidata es:

K = (collision_id, posicion)

Sin embargo, existen las siguientes dependencias:

collision_id → fecha, hora, ubicacion, victimas

(collision_id, posicion) → tipo_vehiculo, factor

La información general del accidente depende únicamente
de collision_id, que es una parte propia de K.

Por tanto, existe una dependencia parcial.

Se realiza la siguiente separación conceptual:

Accidentes(collision_id, fecha, hora, ubicacion, victimas)

Vehiculos(collision_id, posicion, tipo_vehiculo, factor)

La llave primaria de Accidentes es collision_id.

La llave primaria de Vehiculos es compuesta:

(collision_id, posicion)

Los accidentes sin posiciones vehiculares registradas
se conservan en la relación Accidentes.

## 5. Tercera forma normal (3NF)

Una relación está en tercera forma normal si, para toda
dependencia funcional no trivial X → A, se cumple
al menos una de las siguientes condiciones:

1. X es una superllave.
2. A es un atributo primo.

Al introducir identificadores para categorías
vehiculares, factores y ubicaciones, se identifican
las siguientes dependencias:

tipo_id → nombre_tipo

factor_id → nombre_factor

distrito_id → nombre_distrito

ubicacion_id → atributos_geograficos

Si los identificadores y sus descripciones se
almacenaran simultáneamente en las relaciones
principales, existirían dependencias transitivas.

Por ejemplo:

(collision_id, posicion) → tipo_id

tipo_id → nombre_tipo

Por transitividad:

(collision_id, posicion) → nombre_tipo

Para evitar almacenar repetidamente estas descripciones,
se crean relaciones independientes para los catálogos.

También se separa la información geográfica de la
información general del accidente.

El esquema resultante contiene seis relaciones:

- Distritos
- Ubicaciones
- Accidentes
- TiposVehiculo
- FactoresContribuyentes
- VehiculosInvolucrados

La separación de catálogos constituye una decisión de
diseño que permite administrar las categorías de manera
centralizada.

No se supone que el código postal determine necesariamente
el distrito ni que las coordenadas determinen todas las
descripciones de calles.

## 6. Forma normal de Boyce-Codd (BCNF)

Una relación está en BCNF si para toda dependencia
funcional no trivial X → Y, X es una superllave.

Las dependencias funcionales consideradas para el
esquema definitivo son:

### Distritos

distrito_id → nombre

nombre → distrito_id

Ambos atributos son llaves candidatas debido a las
restricciones PRIMARY KEY, UNIQUE y NOT NULL.

### Ubicaciones

ubicacion_id → distrito_id, codigo_postal,
latitud, longitud, calle_principal,
calle_alternativa, calle_transversal

ubicacion_id es la llave primaria.

Adicionalmente, la combinación de atributos geográficos
está sujeta a UNIQUE NULLS NOT DISTINCT.

Esta última restricción permite identificar combinaciones
registradas equivalentes incluso cuando existen nulos,
sin suponer que identifican lugares físicos únicos.

### Accidentes

collision_id → fecha, hora, ubicacion_id,
cantidades de víctimas

collision_id es la llave primaria.

### TiposVehiculo

tipo_id → nombre

nombre → tipo_id

Ambos determinantes son llaves candidatas.

### FactoresContribuyentes

factor_id → nombre

nombre → factor_id

Ambos determinantes son llaves candidatas.

### VehiculosInvolucrados

(collision_id, posicion) → tipo_id, factor_id

El determinante es la llave primaria compuesta.

No se supone que tipo_id determine factor_id ni que
factor_id determine tipo_id.

Bajo las dependencias funcionales identificadas y las
reglas semánticas adoptadas, las relaciones satisfacen BCNF.

## 7. Cuarta forma normal (4NF)

Una dependencia multivaluada X →→ Y expresa que,
para cada valor de X, el conjunto de valores de Y
es independiente del conjunto de valores de los
atributos restantes de la relación.

Una dependencia multivaluada es trivial cuando:

1. Y está contenido en X.
2. La unión de X y Y contiene todos los atributos
   de la relación.

Una relación está en cuarta forma normal si para toda
dependencia multivaluada no trivial X →→ Y,
X es una superllave.

### Dependencias multivaluadas en el proyecto

Un accidente puede tener múltiples posiciones vehiculares
registradas.

Sin embargo, los tipos de vehículos y los factores
contribuyentes no deben tratarse como conjuntos
multivaluados independientes.

Por ejemplo:

| Accidente | Posicion | Tipo | Factor |
|---|---:|---|---|
| A001 | 1 | SEDAN | DISTRACCION |
| A001 | 2 | TAXI | VELOCIDAD |

Si se separaran los tipos de vehículos y los factores
en relaciones independientes vinculadas únicamente
por el identificador del accidente, al reconstruir
la información se obtendría:

| Accidente | Tipo | Factor |
|---|---|---|
| A001 | SEDAN | DISTRACCION |
| A001 | SEDAN | VELOCIDAD |
| A001 | TAXI | DISTRACCION |
| A001 | TAXI | VELOCIDAD |

Dos combinaciones serían espurias y no corresponderían
a las asociaciones originales.

Por esta razón se conserva el atributo posicion como
parte de la llave primaria de VehiculosInvolucrados.

La relación mantiene la correspondencia entre el tipo
de vehículo y su factor contribuyente.

Las dependencias funcionales implican dependencias
multivaluadas. Sin embargo, en el modelo propuesto,
los determinantes de las dependencias funcionales
no triviales identificadas son superllaves.

No se identificaron otras dependencias multivaluadas
no triviales e independientes que requieran una
descomposición adicional.

Por tanto, bajo las dependencias funcionales y
multivaluadas consideradas en el modelo, el esquema
satisface la cuarta forma normal.

Esta conclusión depende de las reglas semánticas
identificadas y no solamente de la presencia de
llaves primarias o de la ausencia de duplicados
en una instancia particular de los datos.

## 8. Esquema relacional definitivo

| Relacion | Llave primaria | Llaves foraneas |
|---|---|---|
| distritos | distrito_id | Ninguna |
| ubicaciones | ubicacion_id | distrito_id |
| accidentes | collision_id | ubicacion_id |
| tipos_vehiculo | tipo_id | Ninguna |
| factores_contribuyentes | factor_id | Ninguna |
| vehiculos_involucrados | collision_id, posicion | collision_id, tipo_id, factor_id |

El esquema fue implementado en PostgreSQL 16.

Se utilizaron las siguientes restricciones:

- PRIMARY KEY
- FOREIGN KEY
- UNIQUE
- NOT NULL
- CHECK
- UNIQUE NULLS NOT DISTINCT
- ON DELETE CASCADE

## 9. Conservación de información

Para verificar la conservación de información se
construyeron dos vistas:

- nyc.v_accidentes_detalle
- nyc.v_vehiculos_detalle

Estas vistas reconstruyen los atributos conservados
en el esquema normalizado mediante operaciones JOIN
y LEFT JOIN.

Se compararon los resultados reconstruidos con las
tablas de staging utilizando EXCEPT ALL en ambas
direcciones.

Sean R los datos limpios y S los datos reconstruidos.

Se verificó que:

R EXCEPT ALL S = conjunto vacío

S EXCEPT ALL R = conjunto vacío

Por tanto, ambas instancias contienen los mismos
registros y multiplicidades para los atributos
comparados.

### Resultados de la validación

| Indicador | Resultado |
|---|---:|
| Accidentes faltantes o modificados | 0 |
| Accidentes adicionales o modificados | 0 |
| Vehículos faltantes o modificados | 0 |
| Vehículos adicionales o modificados | 0 |
| Registros huérfanos | 0 |

Estas pruebas constituyen evidencia empírica de
conservación de información para el conjunto de datos
utilizado.

No sustituyen una demostración general de descomposición
sin pérdida para todas las instancias posibles.

## 10. Reducción de redundancia

Antes de la normalización existían 91,317 registros
con atributos geográficos almacenados conjuntamente
con la información de los accidentes.

Después de separar las ubicaciones se obtuvieron
63,072 combinaciones distintas.

Repeticiones geográficas eliminadas:

91,317 - 63,072 = 28,245

Reducción relativa:

(28,245 / 91,317) × 100 = 30.93 %

La separación permite compartir información geográfica
entre accidentes con combinaciones registradas equivalentes.

Este porcentaje corresponde a la reducción de
repeticiones geográficas y no al ahorro total de
espacio de almacenamiento.

## 11. Resultados finales

| Tabla | Registros |
|---|---:|
| distritos | 5 |
| ubicaciones | 63,072 |
| accidentes | 91,317 |
| tipos_vehiculo | 482 |
| factores_contribuyentes | 56 |
| vehiculos_involucrados | 172,165 |
| Total | 327,097 |

Se conservaron los 91,317 accidentes y las 172,165
posiciones vehiculares registradas.

Los registros con información incompleta se
mantuvieron mediante llaves foráneas opcionales
y valores NULL.

La normalización no modificó arbitrariamente
los totales de víctimas que presentaban
inconsistencias en los datos originales.

## 12. Conclusión

El esquema relacional propuesto reduce la redundancia,
mantiene las asociaciones entre accidentes y vehículos,
centraliza las categorías y garantiza la integridad
referencial mediante restricciones declarativas.

Bajo las dependencias semánticas identificadas,
el diseño satisface las formas normales estudiadas
hasta 4NF.

La conservación de información fue comprobada
experimentalmente mediante la reconstrucción de
los datos y su comparación con las tablas limpias.

Finalmente, las operaciones CRUD fueron verificadas
mediante 46 pruebas automáticas exitosas, seguidas
de una nueva validación de los datos originales.
