BEGIN;

DROP SCHEMA IF EXISTS legacy CASCADE;
CREATE SCHEMA legacy;

CREATE TABLE legacy.clientes_raw (
    cliente_id       integer PRIMARY KEY,
    codigo_cliente   varchar(20) NOT NULL,
    nombre_completo  varchar(150) NOT NULL,
    correo           varchar(150),
    telefono         varchar(30),
    tipo_cliente     varchar(30) NOT NULL,
    pais             varchar(60) NOT NULL,
    estado           varchar(60) NOT NULL,
    ciudad           varchar(60) NOT NULL,
    codigo_postal    varchar(10),
    fecha_registro   date NOT NULL
);

CREATE TABLE legacy.productos_raw (
    producto_id      integer PRIMARY KEY,
    sku              varchar(25) NOT NULL,
    nombre_producto  varchar(150) NOT NULL,
    categoria        varchar(60) NOT NULL,
    marca            varchar(60) NOT NULL,
    proveedor        varchar(120) NOT NULL,
    proveedor_pais   varchar(60) NOT NULL,
    precio           numeric(12,2) NOT NULL,
    unidad_medida    varchar(20) NOT NULL,
    activo           boolean NOT NULL
);

CREATE TABLE legacy.empleados_raw (
    empleado_id      integer PRIMARY KEY,
    numero_empleado  varchar(20) NOT NULL,
    nombre_completo  varchar(150) NOT NULL,
    correo           varchar(150),
    departamento     varchar(60) NOT NULL,
    puesto           varchar(60) NOT NULL,
    sucursal         varchar(80) NOT NULL,
    pais             varchar(60) NOT NULL,
    estado           varchar(60) NOT NULL,
    ciudad           varchar(60) NOT NULL,
    fecha_ingreso    date NOT NULL,
    sueldo           numeric(12,2) NOT NULL
);

CREATE TABLE legacy.ventas_raw (
    venta_id          integer PRIMARY KEY,
    fecha_venta       timestamp NOT NULL,
    codigo_cliente    varchar(20) NOT NULL,
    cliente_nombre    varchar(150) NOT NULL,
    tipo_cliente      varchar(30) NOT NULL,
    producto_sku      varchar(25) NOT NULL,
    producto_nombre   varchar(150) NOT NULL,
    categoria         varchar(60) NOT NULL,
    numero_empleado   varchar(20) NOT NULL,
    empleado_nombre   varchar(150) NOT NULL,
    metodo_pago       varchar(40) NOT NULL,
    estado_venta      varchar(30) NOT NULL,
    cantidad          integer NOT NULL,
    precio_unitario   numeric(12,2) NOT NULL,
    descuento         numeric(12,2) NOT NULL,
    total             numeric(14,2) NOT NULL
);

CREATE TABLE legacy.envios_raw (
    envio_id          integer PRIMARY KEY,
    venta_id          integer NOT NULL,
    numero_guia       varchar(40) NOT NULL,
    transportista     varchar(80) NOT NULL,
    tipo_servicio     varchar(40) NOT NULL,
    estado_envio      varchar(30) NOT NULL,
    destinatario      varchar(150) NOT NULL,
    pais_destino      varchar(60) NOT NULL,
    estado_destino    varchar(60) NOT NULL,
    ciudad_destino    varchar(60) NOT NULL,
    direccion_destino varchar(200) NOT NULL,
    fecha_envio       date NOT NULL,
    fecha_entrega     date,
    costo_envio       numeric(12,2) NOT NULL
);

-- 1,200 clientes. El registro 333 contiene un correo inválido.
INSERT INTO legacy.clientes_raw
SELECT
    g,
    'CLI-' || lpad(g::text, 5, '0'),
    'Cliente ' || g || ' Apellido ' || (g % 100),
    CASE WHEN g = 333 THEN 'correo-invalido'
         ELSE 'cliente' || g || '@ejemplo.com' END,
    '+52-55-' || lpad((10000000 + g)::text, 8, '0'),
    (ARRAY['Minorista','Mayorista','Corporativo','Gobierno'])[1 + (g % 4)],
    CASE WHEN g % 5 = 0 THEN 'Colombia' ELSE 'México' END,
    CASE
        WHEN g % 5 = 0 THEN (ARRAY['Antioquia','Cundinamarca'])[1 + (g % 2)]
        ELSE (ARRAY['Ciudad de México','Jalisco','Nuevo León','Puebla'])[1 + (g % 4)]
    END,
    CASE
        WHEN g % 5 = 0 THEN (ARRAY['Medellín','Bogotá'])[1 + (g % 2)]
        ELSE (ARRAY['Ciudad de México','Guadalajara','Monterrey','Puebla'])[1 + (g % 4)]
    END,
    lpad((10000 + (g % 89999))::text, 5, '0'),
    DATE '2021-01-01' + (g % 1500)
FROM generate_series(1, 1200) AS g;

-- 1,200 productos. El registro 444 contiene un precio inválido.
INSERT INTO legacy.productos_raw
SELECT
    g,
    'SKU-' || lpad(g::text, 6, '0'),
    'Producto de demostración ' || g,
    (ARRAY['Electrónica','Hogar','Oficina','Deportes','Alimentos','Ropa'])[1 + (g % 6)],
    (ARRAY['Nova','Apex','Orion','Lumen','Terra'])[1 + (g % 5)],
    (ARRAY['Distribuidora Norte','Comercial del Centro','Suministros Globales','Importadora Andina'])[1 + (g % 4)],
    (ARRAY['México','Estados Unidos','Colombia','España'])[1 + (g % 4)],
    CASE WHEN g = 444 THEN -10.00 ELSE round((50 + (g % 950) * 1.17)::numeric, 2) END,
    (ARRAY['Pieza','Caja','Kilogramo','Paquete'])[1 + (g % 4)],
    g % 17 <> 0
FROM generate_series(1, 1200) AS g;

-- 1,200 empleados. El registro 555 contiene un correo inválido.
INSERT INTO legacy.empleados_raw
SELECT
    g,
    'EMP-' || lpad(g::text, 5, '0'),
    'Empleado ' || g || ' Apellido ' || (g % 80),
    CASE WHEN g = 555 THEN 'empleado.sin.arroba'
         ELSE 'empleado' || g || '@empresa.com' END,
    (ARRAY['Ventas','Compras','Operaciones','Finanzas','Tecnología','Recursos Humanos'])[1 + (g % 6)],
    (ARRAY['Auxiliar','Analista','Coordinador','Gerente'])[1 + (g % 4)],
    (ARRAY['Centro','Occidente','Norte','Sureste'])[1 + (g % 4)],
    'México',
    (ARRAY['Ciudad de México','Jalisco','Nuevo León','Puebla'])[1 + (g % 4)],
    (ARRAY['Ciudad de México','Guadalajara','Monterrey','Puebla'])[1 + (g % 4)],
    DATE '2018-01-01' + (g % 2500),
    round((8000 + (g % 70) * 550.25)::numeric, 2)
FROM generate_series(1, 1200) AS g;

-- 1,500 ventas. Cada múltiplo de 377 contiene cantidad cero.
INSERT INTO legacy.ventas_raw
SELECT
    g,
    TIMESTAMP '2024-01-01 08:00:00' + (g || ' hours')::interval,
    c.codigo_cliente,
    c.nombre_completo,
    c.tipo_cliente,
    p.sku,
    p.nombre_producto,
    p.categoria,
    e.numero_empleado,
    e.nombre_completo,
    (ARRAY['Efectivo','Tarjeta de crédito','Transferencia','PayPal'])[1 + (g % 4)],
    (ARRAY['Registrada','Pagada','Cancelada','Devuelta'])[1 + (g % 4)],
    CASE WHEN g % 377 = 0 THEN 0 ELSE 1 + (g % 8) END,
    p.precio,
    round(((g % 5) * 10)::numeric, 2),
    round(((CASE WHEN g % 377 = 0 THEN 0 ELSE 1 + (g % 8) END) *
           p.precio - ((g % 5) * 10))::numeric, 2)
FROM generate_series(1, 1500) AS g
JOIN legacy.clientes_raw c ON c.cliente_id = 1 + ((g - 1) % 1200)
JOIN legacy.productos_raw p ON p.producto_id = 1 + ((g - 1) % 1200)
JOIN legacy.empleados_raw e ON e.empleado_id = 1 + ((g - 1) % 1200);

-- 1,200 envíos. Cada múltiplo de 401 contiene costo negativo.
INSERT INTO legacy.envios_raw
SELECT
    g,
    g,
    'GUIA-' || lpad(g::text, 10, '0'),
    (ARRAY['DHL','FedEx','Estafeta','Redpack'])[1 + (g % 4)],
    (ARRAY['Estándar','Exprés','Mismo día'])[1 + (g % 3)],
    (ARRAY['Preparando','En tránsito','Entregado','Incidencia'])[1 + (g % 4)],
    c.nombre_completo,
    c.pais,
    c.estado,
    c.ciudad,
    'Calle ' || g || ', número ' || (10 + g % 500),
    DATE '2024-01-02' + (g % 500),
    CASE WHEN g % 4 = 2
         THEN DATE '2024-01-04' + (g % 500)
         ELSE NULL END,
    CASE WHEN g % 401 = 0 THEN -50.00 ELSE round((80 + (g % 250) * 1.35)::numeric, 2) END
FROM generate_series(1, 1200) AS g
JOIN legacy.clientes_raw c ON c.cliente_id = g;

COMMIT;

