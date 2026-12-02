# Diagrama entidad-relación

## Accidentes vehiculares en Nueva York, 2024

El esquema relacional está compuesto por seis entidades.
Las cardinalidades opcionales permiten conservar información
incompleta sin eliminar registros válidos.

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

## Cardinalidades

| Relación | Cardinalidad |
|---|---|
| Distritos - Ubicaciones | Uno a muchos; distrito opcional |
| Ubicaciones - Accidentes | Uno a muchos |
| Accidentes - Vehículos involucrados | Uno a cero o muchos |
| Tipos de vehículo - Vehículos involucrados | Uno a muchos; tipo opcional |
| Factores - Vehículos involucrados | Uno a muchos; factor opcional |

## Restricciones adicionales

- La llave primaria de vehiculos_involucrados es compuesta:
  (collision_id, posicion).
- La posición debe estar comprendida entre 1 y 5.
- Cada posición debe contener al menos un tipo de vehículo
  o un factor contribuyente.
- Las combinaciones de atributos de ubicación son únicas,
  considerando equivalentes los valores nulos para esta restricción.
- Las cantidades de víctimas deben ser enteros no negativos.
- Los nombres de los catálogos son únicos.
