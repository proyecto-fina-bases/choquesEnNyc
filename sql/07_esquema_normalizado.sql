-- PROYECTO FINAL DE BASES DE DATOS
-- Accidentes vehiculares en Nueva York, 2024
-- Creación del esquema relacional normalizado

BEGIN;

CREATE SCHEMA IF NOT EXISTS nyc;


-- ==========================================
-- 1. DISTRITOS
-- ==========================================

CREATE TABLE nyc.distritos (

    distrito_id INTEGER
        GENERATED ALWAYS AS IDENTITY
        PRIMARY KEY,

    nombre TEXT NOT NULL UNIQUE,

    CHECK (BTRIM(nombre) <> '')

);


-- ==========================================
-- 2. UBICACIONES
-- ==========================================

CREATE TABLE nyc.ubicaciones (

    ubicacion_id INTEGER
        GENERATED ALWAYS AS IDENTITY
        PRIMARY KEY,

    distrito_id INTEGER
        REFERENCES nyc.distritos(distrito_id),

    codigo_postal TEXT,

    latitud NUMERIC,

    longitud NUMERIC,

    calle_principal TEXT,

    calle_alternativa TEXT,

    calle_transversal TEXT,

    CHECK (
        latitud BETWEEN -90 AND 90
    ),

    CHECK (
        longitud BETWEEN -180 AND 180
    ),

    CHECK (
        (latitud IS NULL) =
        (longitud IS NULL)
    ),

    UNIQUE NULLS NOT DISTINCT (
        distrito_id,
        codigo_postal,
        latitud,
        longitud,
        calle_principal,
        calle_alternativa,
        calle_transversal
    )

);


-- ==========================================
-- 3. ACCIDENTES
-- ==========================================

CREATE TABLE nyc.accidentes (

    collision_id TEXT PRIMARY KEY,

    fecha DATE NOT NULL,

    hora TIME NOT NULL,

    ubicacion_id INTEGER NOT NULL
        REFERENCES nyc.ubicaciones(ubicacion_id),

    personas_lesionadas INTEGER NOT NULL
        CHECK (personas_lesionadas >= 0),

    personas_fallecidas INTEGER NOT NULL
        CHECK (personas_fallecidas >= 0),

    peatones_lesionados INTEGER NOT NULL
        CHECK (peatones_lesionados >= 0),

    peatones_fallecidos INTEGER NOT NULL
        CHECK (peatones_fallecidos >= 0),

    ciclistas_lesionados INTEGER NOT NULL
        CHECK (ciclistas_lesionados >= 0),

    ciclistas_fallecidos INTEGER NOT NULL
        CHECK (ciclistas_fallecidos >= 0),

    automovilistas_lesionados INTEGER NOT NULL
        CHECK (automovilistas_lesionados >= 0),

    automovilistas_fallecidos INTEGER NOT NULL
        CHECK (automovilistas_fallecidos >= 0),

    CHECK (
        collision_id ~ '^[0-9a-fA-F]{32}$'
    )

);


-- ==========================================
-- 4. TIPOS DE VEHÍCULOS
-- ==========================================

CREATE TABLE nyc.tipos_vehiculo (

    tipo_id INTEGER
        GENERATED ALWAYS AS IDENTITY
        PRIMARY KEY,

    nombre TEXT NOT NULL UNIQUE,

    CHECK (BTRIM(nombre) <> '')

);


-- ==========================================
-- 5. FACTORES CONTRIBUYENTES
-- ==========================================

CREATE TABLE nyc.factores_contribuyentes (

    factor_id INTEGER
        GENERATED ALWAYS AS IDENTITY
        PRIMARY KEY,

    nombre TEXT NOT NULL UNIQUE,

    CHECK (BTRIM(nombre) <> '')

);


-- ==========================================
-- 6. VEHÍCULOS INVOLUCRADOS
-- ==========================================

CREATE TABLE nyc.vehiculos_involucrados (

    collision_id TEXT NOT NULL
        REFERENCES nyc.accidentes(collision_id)
        ON DELETE CASCADE,

    posicion SMALLINT NOT NULL
        CHECK (posicion BETWEEN 1 AND 5),

    tipo_id INTEGER
        REFERENCES nyc.tipos_vehiculo(tipo_id),

    factor_id INTEGER
        REFERENCES nyc.factores_contribuyentes(factor_id),

    PRIMARY KEY (
        collision_id,
        posicion
    ),

    CHECK (
        tipo_id IS NOT NULL
        OR factor_id IS NOT NULL
    )

);


-- ==========================================
-- 7. ÍNDICES
-- ==========================================

CREATE INDEX idx_accidentes_fecha
ON nyc.accidentes(fecha);

CREATE INDEX idx_accidentes_ubicacion
ON nyc.accidentes(ubicacion_id);

CREATE INDEX idx_ubicaciones_distrito
ON nyc.ubicaciones(distrito_id);

CREATE INDEX idx_vehiculos_tipo
ON nyc.vehiculos_involucrados(tipo_id);

CREATE INDEX idx_vehiculos_factor
ON nyc.vehiculos_involucrados(factor_id);


COMMIT;


-- Verificar las tablas creadas

SELECT
    table_schema,
    table_name
FROM information_schema.tables
WHERE table_schema = 'nyc'
  AND table_type = 'BASE TABLE'
ORDER BY table_name;
