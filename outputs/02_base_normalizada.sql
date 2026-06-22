BEGIN;

DROP SCHEMA IF EXISTS normalizado CASCADE;
CREATE SCHEMA normalizado;

CREATE TABLE normalizado.pais (
    pais_id      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre       varchar(60) NOT NULL UNIQUE
);

CREATE TABLE normalizado.estado (
    estado_id    bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    pais_id      bigint NOT NULL REFERENCES normalizado.pais,
    nombre       varchar(60) NOT NULL,
    UNIQUE (pais_id, nombre)
);

CREATE TABLE normalizado.ciudad (
    ciudad_id    bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    estado_id    bigint NOT NULL REFERENCES normalizado.estado,
    nombre       varchar(60) NOT NULL,
    UNIQUE (estado_id, nombre)
);

CREATE TABLE normalizado.tipo_cliente (
    tipo_cliente_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre          varchar(30) NOT NULL UNIQUE
);

CREATE TABLE normalizado.categoria_producto (
    categoria_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre       varchar(60) NOT NULL UNIQUE
);

CREATE TABLE normalizado.marca (
    marca_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre   varchar(60) NOT NULL UNIQUE
);

CREATE TABLE normalizado.proveedor (
    proveedor_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre       varchar(120) NOT NULL,
    pais_id      bigint NOT NULL REFERENCES normalizado.pais,
    UNIQUE (nombre, pais_id)
);

CREATE TABLE normalizado.departamento (
    departamento_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre          varchar(60) NOT NULL UNIQUE
);

CREATE TABLE normalizado.puesto (
    puesto_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre    varchar(60) NOT NULL UNIQUE
);

CREATE TABLE normalizado.sucursal (
    sucursal_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre      varchar(80) NOT NULL,
    ciudad_id   bigint NOT NULL REFERENCES normalizado.ciudad,
    UNIQUE (nombre, ciudad_id)
);

CREATE TABLE normalizado.metodo_pago (
    metodo_pago_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre         varchar(40) NOT NULL UNIQUE
);

CREATE TABLE normalizado.estado_venta (
    estado_venta_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre          varchar(30) NOT NULL UNIQUE
);

CREATE TABLE normalizado.transportista (
    transportista_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre            varchar(80) NOT NULL UNIQUE
);

CREATE TABLE normalizado.tipo_servicio (
    tipo_servicio_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre           varchar(40) NOT NULL UNIQUE
);

CREATE TABLE normalizado.estado_envio (
    estado_envio_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre          varchar(30) NOT NULL UNIQUE
);

CREATE TABLE normalizado.cliente (
    cliente_id       bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    codigo           varchar(20) NOT NULL UNIQUE,
    nombre_completo  varchar(150) NOT NULL,
    correo           varchar(150) UNIQUE,
    telefono         varchar(30),
    tipo_cliente_id  bigint NOT NULL REFERENCES normalizado.tipo_cliente,
    ciudad_id        bigint NOT NULL REFERENCES normalizado.ciudad,
    codigo_postal    varchar(10),
    fecha_registro   date NOT NULL,
    CONSTRAINT ck_cliente_correo
        CHECK (correo IS NULL OR correo ~* '^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}$')
);

CREATE TABLE normalizado.producto (
    producto_id      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    sku              varchar(25) NOT NULL UNIQUE,
    nombre           varchar(150) NOT NULL,
    categoria_id     bigint NOT NULL REFERENCES normalizado.categoria_producto,
    marca_id         bigint NOT NULL REFERENCES normalizado.marca,
    proveedor_id     bigint NOT NULL REFERENCES normalizado.proveedor,
    precio           numeric(12,2) NOT NULL CHECK (precio > 0),
    unidad_medida    varchar(20) NOT NULL,
    activo           boolean NOT NULL
);

CREATE TABLE normalizado.empleado (
    empleado_id      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    numero           varchar(20) NOT NULL UNIQUE,
    nombre_completo  varchar(150) NOT NULL,
    correo           varchar(150) UNIQUE,
    departamento_id  bigint NOT NULL REFERENCES normalizado.departamento,
    puesto_id        bigint NOT NULL REFERENCES normalizado.puesto,
    sucursal_id      bigint NOT NULL REFERENCES normalizado.sucursal,
    fecha_ingreso    date NOT NULL,
    sueldo           numeric(12,2) NOT NULL CHECK (sueldo > 0),
    CONSTRAINT ck_empleado_correo
        CHECK (correo IS NULL OR correo ~* '^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}$')
);

CREATE TABLE normalizado.venta (
    venta_id         bigint PRIMARY KEY,
    fecha_venta      timestamp NOT NULL,
    cliente_id       bigint NOT NULL REFERENCES normalizado.cliente,
    empleado_id      bigint NOT NULL REFERENCES normalizado.empleado,
    metodo_pago_id   bigint NOT NULL REFERENCES normalizado.metodo_pago,
    estado_venta_id  bigint NOT NULL REFERENCES normalizado.estado_venta,
    descuento        numeric(12,2) NOT NULL CHECK (descuento >= 0),
    total            numeric(14,2) NOT NULL CHECK (total >= 0)
);

CREATE TABLE normalizado.detalle_venta (
    detalle_venta_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    venta_id         bigint NOT NULL REFERENCES normalizado.venta ON DELETE CASCADE,
    producto_id      bigint NOT NULL REFERENCES normalizado.producto,
    cantidad         integer NOT NULL CHECK (cantidad > 0),
    precio_unitario  numeric(12,2) NOT NULL CHECK (precio_unitario > 0),
    UNIQUE (venta_id, producto_id)
);

CREATE TABLE normalizado.envio (
    envio_id          bigint PRIMARY KEY,
    venta_id          bigint NOT NULL UNIQUE REFERENCES normalizado.venta,
    numero_guia       varchar(40) NOT NULL UNIQUE,
    transportista_id  bigint NOT NULL REFERENCES normalizado.transportista,
    tipo_servicio_id  bigint NOT NULL REFERENCES normalizado.tipo_servicio,
    estado_envio_id   bigint NOT NULL REFERENCES normalizado.estado_envio,
    destinatario      varchar(150) NOT NULL,
    ciudad_id         bigint NOT NULL REFERENCES normalizado.ciudad,
    direccion_destino varchar(200) NOT NULL,
    fecha_envio       date NOT NULL,
    fecha_entrega     date,
    costo_envio       numeric(12,2) NOT NULL CHECK (costo_envio >= 0),
    CHECK (fecha_entrega IS NULL OR fecha_entrega >= fecha_envio)
);

CREATE TABLE normalizado.log_migracion (
    log_id              bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    fecha_hora          timestamptz NOT NULL DEFAULT clock_timestamp(),
    proceso             varchar(80) NOT NULL,
    tabla_origen        varchar(80) NOT NULL,
    identificador_origen varchar(100),
    codigo_sqlstate     varchar(5),
    mensaje_error       text NOT NULL,
    datos_origen        jsonb
);

CREATE INDEX ix_log_migracion_tabla
    ON normalizado.log_migracion (tabla_origen, fecha_hora);

COMMIT;

