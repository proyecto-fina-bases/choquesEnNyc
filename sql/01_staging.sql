-- Proyecto final de Bases de Datos
-- Accidentes vehiculares en Nueva York
-- Etapa 1: Creación del esquema de staging

CREATE SCHEMA IF NOT EXISTS staging;

CREATE TABLE IF NOT EXISTS staging.choques_raw (

    -- Información temporal
    crash_date TEXT,
    crash_time TEXT,

    -- Información geográfica
    borough TEXT,
    zip_code TEXT,
    latitude TEXT,
    longitude TEXT,
    location TEXT,
    on_street_name TEXT,
    off_street_name TEXT,
    cross_street_name TEXT,

    -- Información de víctimas
    number_of_persons_injured TEXT,
    number_of_persons_killed TEXT,
    number_of_pedestrians_injured TEXT,
    number_of_pedestrians_killed TEXT,
    number_of_cyclist_injured TEXT,
    number_of_cyclist_killed TEXT,
    number_of_motorist_injured TEXT,
    number_of_motorist_killed TEXT,

    -- Factores contribuyentes
    contributing_factor_vehicle_1 TEXT,
    contributing_factor_vehicle_2 TEXT,
    contributing_factor_vehicle_3 TEXT,
    contributing_factor_vehicle_4 TEXT,
    contributing_factor_vehicle_5 TEXT,

    -- Identificador del accidente
    collision_id TEXT,

    -- Tipos de vehículos involucrados
    vehicle_type_code1 TEXT,
    vehicle_type_code2 TEXT,
    vehicle_type_code_3 TEXT,
    vehicle_type_code_4 TEXT,
    vehicle_type_code_5 TEXT

);
