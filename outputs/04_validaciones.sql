-- 1. Las cinco tablas fuente deben tener al menos 1,000 registros.
SELECT 'clientes_raw' AS tabla, count(*) AS registros FROM legacy.clientes_raw
UNION ALL
SELECT 'productos_raw', count(*) FROM legacy.productos_raw
UNION ALL
SELECT 'empleados_raw', count(*) FROM legacy.empleados_raw
UNION ALL
SELECT 'ventas_raw', count(*) FROM legacy.ventas_raw
UNION ALL
SELECT 'envios_raw', count(*) FROM legacy.envios_raw
ORDER BY tabla;

-- 2. Conteos principales del destino.
SELECT 'cliente' AS tabla, count(*) AS registros FROM normalizado.cliente
UNION ALL
SELECT 'producto', count(*) FROM normalizado.producto
UNION ALL
SELECT 'empleado', count(*) FROM normalizado.empleado
UNION ALL
SELECT 'venta', count(*) FROM normalizado.venta
UNION ALL
SELECT 'detalle_venta', count(*) FROM normalizado.detalle_venta
UNION ALL
SELECT 'envio', count(*) FROM normalizado.envio
ORDER BY tabla;

-- 3. Resumen de excepciones por tabla de origen.
SELECT
    tabla_origen,
    codigo_sqlstate,
    count(*) AS errores,
    min(mensaje_error) AS ejemplo
FROM normalizado.log_migracion
GROUP BY tabla_origen, codigo_sqlstate
ORDER BY tabla_origen, codigo_sqlstate;

-- 4. Detalle de los últimos errores.
SELECT
    log_id,
    fecha_hora,
    tabla_origen,
    identificador_origen,
    codigo_sqlstate,
    mensaje_error
FROM normalizado.log_migracion
ORDER BY log_id DESC
LIMIT 20;

-- 5. Ejemplo de consulta ya normalizada.
SELECT
    v.venta_id,
    v.fecha_venta,
    c.codigo AS cliente,
    c.nombre_completo,
    p.sku,
    p.nombre AS producto,
    cp.nombre AS categoria,
    dv.cantidad,
    dv.precio_unitario,
    mp.nombre AS metodo_pago,
    ev.nombre AS estado_venta
FROM normalizado.venta v
JOIN normalizado.cliente c ON c.cliente_id = v.cliente_id
JOIN normalizado.detalle_venta dv ON dv.venta_id = v.venta_id
JOIN normalizado.producto p ON p.producto_id = dv.producto_id
JOIN normalizado.categoria_producto cp ON cp.categoria_id = p.categoria_id
JOIN normalizado.metodo_pago mp ON mp.metodo_pago_id = v.metodo_pago_id
JOIN normalizado.estado_venta ev ON ev.estado_venta_id = v.estado_venta_id
ORDER BY v.venta_id
LIMIT 25;

-- 6. Debe devolver cero: ventas sin detalle.
SELECT count(*) AS ventas_sin_detalle
FROM normalizado.venta v
LEFT JOIN normalizado.detalle_venta d ON d.venta_id = v.venta_id
WHERE d.detalle_venta_id IS NULL;

