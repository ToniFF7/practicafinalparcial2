DO $migracion$
DECLARE
    c_clientes CURSOR FOR SELECT * FROM legacy.clientes_raw ORDER BY cliente_id;
    c_productos CURSOR FOR SELECT * FROM legacy.productos_raw ORDER BY producto_id;
    c_empleados CURSOR FOR SELECT * FROM legacy.empleados_raw ORDER BY empleado_id;
    c_ventas CURSOR FOR SELECT * FROM legacy.ventas_raw ORDER BY venta_id;
    c_envios CURSOR FOR SELECT * FROM legacy.envios_raw ORDER BY envio_id;

    r record;
    v_pais_id bigint;
    v_estado_id bigint;
    v_ciudad_id bigint;
    v_tipo_cliente_id bigint;
    v_categoria_id bigint;
    v_marca_id bigint;
    v_proveedor_id bigint;
    v_departamento_id bigint;
    v_puesto_id bigint;
    v_sucursal_id bigint;
    v_cliente_id bigint;
    v_producto_id bigint;
    v_empleado_id bigint;
    v_metodo_pago_id bigint;
    v_estado_venta_id bigint;
    v_transportista_id bigint;
    v_tipo_servicio_id bigint;
    v_estado_envio_id bigint;
    v_ok integer := 0;
    v_error integer := 0;
    v_sqlstate text;
    v_mensaje text;
BEGIN
    -- Cada registro usa un subbloque. Si falla, PostgreSQL revierte solamente
    -- las operaciones de ese subbloque y permite guardar el error y continuar.
    OPEN c_clientes;
    LOOP
        FETCH c_clientes INTO r;
        EXIT WHEN NOT FOUND;
        BEGIN
            INSERT INTO normalizado.pais(nombre)
            VALUES (trim(r.pais))
            ON CONFLICT (nombre) DO UPDATE SET nombre = EXCLUDED.nombre
            RETURNING pais_id INTO v_pais_id;

            INSERT INTO normalizado.estado(pais_id, nombre)
            VALUES (v_pais_id, trim(r.estado))
            ON CONFLICT (pais_id, nombre) DO UPDATE SET nombre = EXCLUDED.nombre
            RETURNING estado_id INTO v_estado_id;

            INSERT INTO normalizado.ciudad(estado_id, nombre)
            VALUES (v_estado_id, trim(r.ciudad))
            ON CONFLICT (estado_id, nombre) DO UPDATE SET nombre = EXCLUDED.nombre
            RETURNING ciudad_id INTO v_ciudad_id;

            INSERT INTO normalizado.tipo_cliente(nombre)
            VALUES (trim(r.tipo_cliente))
            ON CONFLICT (nombre) DO UPDATE SET nombre = EXCLUDED.nombre
            RETURNING tipo_cliente_id INTO v_tipo_cliente_id;

            INSERT INTO normalizado.cliente
                (codigo, nombre_completo, correo, telefono, tipo_cliente_id,
                 ciudad_id, codigo_postal, fecha_registro)
            VALUES
                (r.codigo_cliente, trim(r.nombre_completo), lower(trim(r.correo)),
                 r.telefono, v_tipo_cliente_id, v_ciudad_id, r.codigo_postal,
                 r.fecha_registro)
            ON CONFLICT (codigo) DO UPDATE SET
                nombre_completo = EXCLUDED.nombre_completo,
                correo = EXCLUDED.correo,
                telefono = EXCLUDED.telefono,
                tipo_cliente_id = EXCLUDED.tipo_cliente_id,
                ciudad_id = EXCLUDED.ciudad_id,
                codigo_postal = EXCLUDED.codigo_postal,
                fecha_registro = EXCLUDED.fecha_registro;
            v_ok := v_ok + 1;
        EXCEPTION WHEN OTHERS THEN
            GET STACKED DIAGNOSTICS
                v_sqlstate = RETURNED_SQLSTATE,
                v_mensaje = MESSAGE_TEXT;
            INSERT INTO normalizado.log_migracion
                (proceso, tabla_origen, identificador_origen,
                 codigo_sqlstate, mensaje_error, datos_origen)
            VALUES
                ('MIGRACION_GENERAL', 'clientes_raw', r.cliente_id::text,
                 v_sqlstate, v_mensaje, to_jsonb(r));
            v_error := v_error + 1;
        END;
    END LOOP;
    CLOSE c_clientes;

    OPEN c_productos;
    LOOP
        FETCH c_productos INTO r;
        EXIT WHEN NOT FOUND;
        BEGIN
            INSERT INTO normalizado.pais(nombre)
            VALUES (trim(r.proveedor_pais))
            ON CONFLICT (nombre) DO UPDATE SET nombre = EXCLUDED.nombre
            RETURNING pais_id INTO v_pais_id;

            INSERT INTO normalizado.categoria_producto(nombre)
            VALUES (trim(r.categoria))
            ON CONFLICT (nombre) DO UPDATE SET nombre = EXCLUDED.nombre
            RETURNING categoria_id INTO v_categoria_id;

            INSERT INTO normalizado.marca(nombre)
            VALUES (trim(r.marca))
            ON CONFLICT (nombre) DO UPDATE SET nombre = EXCLUDED.nombre
            RETURNING marca_id INTO v_marca_id;

            INSERT INTO normalizado.proveedor(nombre, pais_id)
            VALUES (trim(r.proveedor), v_pais_id)
            ON CONFLICT (nombre, pais_id) DO UPDATE SET nombre = EXCLUDED.nombre
            RETURNING proveedor_id INTO v_proveedor_id;

            INSERT INTO normalizado.producto
                (sku, nombre, categoria_id, marca_id, proveedor_id,
                 precio, unidad_medida, activo)
            VALUES
                (r.sku, trim(r.nombre_producto), v_categoria_id, v_marca_id,
                 v_proveedor_id, r.precio, trim(r.unidad_medida), r.activo)
            ON CONFLICT (sku) DO UPDATE SET
                nombre = EXCLUDED.nombre,
                categoria_id = EXCLUDED.categoria_id,
                marca_id = EXCLUDED.marca_id,
                proveedor_id = EXCLUDED.proveedor_id,
                precio = EXCLUDED.precio,
                unidad_medida = EXCLUDED.unidad_medida,
                activo = EXCLUDED.activo;
            v_ok := v_ok + 1;
        EXCEPTION WHEN OTHERS THEN
            GET STACKED DIAGNOSTICS
                v_sqlstate = RETURNED_SQLSTATE,
                v_mensaje = MESSAGE_TEXT;
            INSERT INTO normalizado.log_migracion
                (proceso, tabla_origen, identificador_origen,
                 codigo_sqlstate, mensaje_error, datos_origen)
            VALUES
                ('MIGRACION_GENERAL', 'productos_raw', r.producto_id::text,
                 v_sqlstate, v_mensaje, to_jsonb(r));
            v_error := v_error + 1;
        END;
    END LOOP;
    CLOSE c_productos;

    OPEN c_empleados;
    LOOP
        FETCH c_empleados INTO r;
        EXIT WHEN NOT FOUND;
        BEGIN
            INSERT INTO normalizado.pais(nombre)
            VALUES (trim(r.pais))
            ON CONFLICT (nombre) DO UPDATE SET nombre = EXCLUDED.nombre
            RETURNING pais_id INTO v_pais_id;

            INSERT INTO normalizado.estado(pais_id, nombre)
            VALUES (v_pais_id, trim(r.estado))
            ON CONFLICT (pais_id, nombre) DO UPDATE SET nombre = EXCLUDED.nombre
            RETURNING estado_id INTO v_estado_id;

            INSERT INTO normalizado.ciudad(estado_id, nombre)
            VALUES (v_estado_id, trim(r.ciudad))
            ON CONFLICT (estado_id, nombre) DO UPDATE SET nombre = EXCLUDED.nombre
            RETURNING ciudad_id INTO v_ciudad_id;

            INSERT INTO normalizado.departamento(nombre)
            VALUES (trim(r.departamento))
            ON CONFLICT (nombre) DO UPDATE SET nombre = EXCLUDED.nombre
            RETURNING departamento_id INTO v_departamento_id;

            INSERT INTO normalizado.puesto(nombre)
            VALUES (trim(r.puesto))
            ON CONFLICT (nombre) DO UPDATE SET nombre = EXCLUDED.nombre
            RETURNING puesto_id INTO v_puesto_id;

            INSERT INTO normalizado.sucursal(nombre, ciudad_id)
            VALUES (trim(r.sucursal), v_ciudad_id)
            ON CONFLICT (nombre, ciudad_id) DO UPDATE SET nombre = EXCLUDED.nombre
            RETURNING sucursal_id INTO v_sucursal_id;

            INSERT INTO normalizado.empleado
                (numero, nombre_completo, correo, departamento_id, puesto_id,
                 sucursal_id, fecha_ingreso, sueldo)
            VALUES
                (r.numero_empleado, trim(r.nombre_completo), lower(trim(r.correo)),
                 v_departamento_id, v_puesto_id, v_sucursal_id,
                 r.fecha_ingreso, r.sueldo)
            ON CONFLICT (numero) DO UPDATE SET
                nombre_completo = EXCLUDED.nombre_completo,
                correo = EXCLUDED.correo,
                departamento_id = EXCLUDED.departamento_id,
                puesto_id = EXCLUDED.puesto_id,
                sucursal_id = EXCLUDED.sucursal_id,
                fecha_ingreso = EXCLUDED.fecha_ingreso,
                sueldo = EXCLUDED.sueldo;
            v_ok := v_ok + 1;
        EXCEPTION WHEN OTHERS THEN
            GET STACKED DIAGNOSTICS
                v_sqlstate = RETURNED_SQLSTATE,
                v_mensaje = MESSAGE_TEXT;
            INSERT INTO normalizado.log_migracion
                (proceso, tabla_origen, identificador_origen,
                 codigo_sqlstate, mensaje_error, datos_origen)
            VALUES
                ('MIGRACION_GENERAL', 'empleados_raw', r.empleado_id::text,
                 v_sqlstate, v_mensaje, to_jsonb(r));
            v_error := v_error + 1;
        END;
    END LOOP;
    CLOSE c_empleados;

    OPEN c_ventas;
    LOOP
        FETCH c_ventas INTO r;
        EXIT WHEN NOT FOUND;
        BEGIN
            IF r.cantidad <= 0 THEN
                RAISE EXCEPTION USING
                    ERRCODE = 'P0001',
                    MESSAGE = 'La cantidad de la venta debe ser mayor que cero';
            END IF;

            SELECT cliente_id INTO STRICT v_cliente_id
            FROM normalizado.cliente WHERE codigo = r.codigo_cliente;

            SELECT producto_id INTO STRICT v_producto_id
            FROM normalizado.producto WHERE sku = r.producto_sku;

            SELECT empleado_id INTO STRICT v_empleado_id
            FROM normalizado.empleado WHERE numero = r.numero_empleado;

            INSERT INTO normalizado.metodo_pago(nombre)
            VALUES (trim(r.metodo_pago))
            ON CONFLICT (nombre) DO UPDATE SET nombre = EXCLUDED.nombre
            RETURNING metodo_pago_id INTO v_metodo_pago_id;

            INSERT INTO normalizado.estado_venta(nombre)
            VALUES (trim(r.estado_venta))
            ON CONFLICT (nombre) DO UPDATE SET nombre = EXCLUDED.nombre
            RETURNING estado_venta_id INTO v_estado_venta_id;

            INSERT INTO normalizado.venta
                (venta_id, fecha_venta, cliente_id, empleado_id,
                 metodo_pago_id, estado_venta_id, descuento, total)
            VALUES
                (r.venta_id, r.fecha_venta, v_cliente_id, v_empleado_id,
                 v_metodo_pago_id, v_estado_venta_id, r.descuento, r.total)
            ON CONFLICT (venta_id) DO UPDATE SET
                fecha_venta = EXCLUDED.fecha_venta,
                cliente_id = EXCLUDED.cliente_id,
                empleado_id = EXCLUDED.empleado_id,
                metodo_pago_id = EXCLUDED.metodo_pago_id,
                estado_venta_id = EXCLUDED.estado_venta_id,
                descuento = EXCLUDED.descuento,
                total = EXCLUDED.total;

            INSERT INTO normalizado.detalle_venta
                (venta_id, producto_id, cantidad, precio_unitario)
            VALUES
                (r.venta_id, v_producto_id, r.cantidad, r.precio_unitario)
            ON CONFLICT (venta_id, producto_id) DO UPDATE SET
                cantidad = EXCLUDED.cantidad,
                precio_unitario = EXCLUDED.precio_unitario;
            v_ok := v_ok + 1;
        EXCEPTION WHEN OTHERS THEN
            GET STACKED DIAGNOSTICS
                v_sqlstate = RETURNED_SQLSTATE,
                v_mensaje = MESSAGE_TEXT;
            INSERT INTO normalizado.log_migracion
                (proceso, tabla_origen, identificador_origen,
                 codigo_sqlstate, mensaje_error, datos_origen)
            VALUES
                ('MIGRACION_GENERAL', 'ventas_raw', r.venta_id::text,
                 v_sqlstate, v_mensaje, to_jsonb(r));
            v_error := v_error + 1;
        END;
    END LOOP;
    CLOSE c_ventas;

    OPEN c_envios;
    LOOP
        FETCH c_envios INTO r;
        EXIT WHEN NOT FOUND;
        BEGIN
            IF r.costo_envio < 0 THEN
                RAISE EXCEPTION USING
                    ERRCODE = 'P0001',
                    MESSAGE = 'El costo de envío no puede ser negativo';
            END IF;

            PERFORM 1 FROM normalizado.venta WHERE venta_id = r.venta_id;
            IF NOT FOUND THEN
                RAISE EXCEPTION USING
                    ERRCODE = 'P0002',
                    MESSAGE = 'No existe la venta normalizada asociada al envío';
            END IF;

            INSERT INTO normalizado.pais(nombre)
            VALUES (trim(r.pais_destino))
            ON CONFLICT (nombre) DO UPDATE SET nombre = EXCLUDED.nombre
            RETURNING pais_id INTO v_pais_id;

            INSERT INTO normalizado.estado(pais_id, nombre)
            VALUES (v_pais_id, trim(r.estado_destino))
            ON CONFLICT (pais_id, nombre) DO UPDATE SET nombre = EXCLUDED.nombre
            RETURNING estado_id INTO v_estado_id;

            INSERT INTO normalizado.ciudad(estado_id, nombre)
            VALUES (v_estado_id, trim(r.ciudad_destino))
            ON CONFLICT (estado_id, nombre) DO UPDATE SET nombre = EXCLUDED.nombre
            RETURNING ciudad_id INTO v_ciudad_id;

            INSERT INTO normalizado.transportista(nombre)
            VALUES (trim(r.transportista))
            ON CONFLICT (nombre) DO UPDATE SET nombre = EXCLUDED.nombre
            RETURNING transportista_id INTO v_transportista_id;

            INSERT INTO normalizado.tipo_servicio(nombre)
            VALUES (trim(r.tipo_servicio))
            ON CONFLICT (nombre) DO UPDATE SET nombre = EXCLUDED.nombre
            RETURNING tipo_servicio_id INTO v_tipo_servicio_id;

            INSERT INTO normalizado.estado_envio(nombre)
            VALUES (trim(r.estado_envio))
            ON CONFLICT (nombre) DO UPDATE SET nombre = EXCLUDED.nombre
            RETURNING estado_envio_id INTO v_estado_envio_id;

            INSERT INTO normalizado.envio
                (envio_id, venta_id, numero_guia, transportista_id,
                 tipo_servicio_id, estado_envio_id, destinatario, ciudad_id,
                 direccion_destino, fecha_envio, fecha_entrega, costo_envio)
            VALUES
                (r.envio_id, r.venta_id, r.numero_guia, v_transportista_id,
                 v_tipo_servicio_id, v_estado_envio_id, r.destinatario,
                 v_ciudad_id, r.direccion_destino, r.fecha_envio,
                 r.fecha_entrega, r.costo_envio)
            ON CONFLICT (envio_id) DO UPDATE SET
                venta_id = EXCLUDED.venta_id,
                numero_guia = EXCLUDED.numero_guia,
                transportista_id = EXCLUDED.transportista_id,
                tipo_servicio_id = EXCLUDED.tipo_servicio_id,
                estado_envio_id = EXCLUDED.estado_envio_id,
                destinatario = EXCLUDED.destinatario,
                ciudad_id = EXCLUDED.ciudad_id,
                direccion_destino = EXCLUDED.direccion_destino,
                fecha_envio = EXCLUDED.fecha_envio,
                fecha_entrega = EXCLUDED.fecha_entrega,
                costo_envio = EXCLUDED.costo_envio;
            v_ok := v_ok + 1;
        EXCEPTION WHEN OTHERS THEN
            GET STACKED DIAGNOSTICS
                v_sqlstate = RETURNED_SQLSTATE,
                v_mensaje = MESSAGE_TEXT;
            INSERT INTO normalizado.log_migracion
                (proceso, tabla_origen, identificador_origen,
                 codigo_sqlstate, mensaje_error, datos_origen)
            VALUES
                ('MIGRACION_GENERAL', 'envios_raw', r.envio_id::text,
                 v_sqlstate, v_mensaje, to_jsonb(r));
            v_error := v_error + 1;
        END;
    END LOOP;
    CLOSE c_envios;

    RAISE NOTICE 'Migración terminada. Registros correctos: %, errores: %',
        v_ok, v_error;
END;
$migracion$ LANGUAGE plpgsql;

