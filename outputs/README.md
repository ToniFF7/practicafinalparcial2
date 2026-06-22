# Práctica: migración y normalización en PostgreSQL

## Objetivo

Partir de una base desnormalizada con cinco tablas y migrarla a un modelo
normalizado. La migración se realiza con un bloque anónimo PL/pgSQL, cursores
explícitos y manejo de excepciones por registro.

## Requisitos

- PostgreSQL 13 o superior.
- Un usuario con permiso para crear esquemas y tablas.
- `psql` si se desea usar el guion maestro.

## Archivos

1. `01_base_desnormalizada.sql`: crea el esquema `legacy`, sus cinco tablas y
   genera al menos 1,000 registros por tabla.
2. `02_base_normalizada.sql`: crea el esquema `normalizado`, catálogos,
   entidades, tablas transaccionales y la bitácora.
3. `03_migracion_cursor.sql`: migra los datos mediante un bloque `DO`, cursores
   explícitos y bloques `EXCEPTION`.
4. `04_validaciones.sql`: comprueba cantidades, integridad y errores registrados.
5. `00_ejecutar_todo.sql`: ejecuta todos los archivos en orden desde `psql`.

## Ejecución

Desde esta carpeta:

```bash
psql -U postgres -d nombre_base -f 00_ejecutar_todo.sql
```

También se puede abrir cada archivo en pgAdmin y ejecutarlo en el orden indicado.
El archivo maestro usa `\ir`, una instrucción propia de `psql`; en pgAdmin deben
ejecutarse los cuatro scripts individualmente.

> Los scripts eliminan y vuelven a crear los esquemas `legacy` y `normalizado`.
> No deben ejecutarse sobre esquemas con información que se necesite conservar.

## Escenario

La empresa conserva información repetida dentro de cinco tablas:

- `clientes_raw`: tipo de cliente, país, estado y ciudad como texto.
- `productos_raw`: categoría, marca, proveedor y país del proveedor como texto.
- `empleados_raw`: departamento, puesto, sucursal y ubicación como texto.
- `ventas_raw`: datos de cliente, producto, empleado, pago y estado repetidos.
- `envios_raw`: transportista, servicio, estado y destino repetidos.

Esos valores se convierten en catálogos en el esquema `normalizado`.

## Errores intencionales

La carga fuente incluye algunos registros incorrectos para probar el manejo de
excepciones:

- correos de cliente y empleado con formato inválido;
- precios o cantidades no válidos;
- costos de envío negativos.

Cada error se captura sin cancelar la migración completa y se almacena en
`normalizado.log_migracion`, incluyendo tabla origen, identificador, SQLSTATE,
mensaje y datos originales en formato JSONB.

## Resultados esperados de la primera ejecución

| Tabla | Registros fuente | Registros migrados |
|---|---:|---:|
| Clientes | 1,200 | 1,199 |
| Productos | 1,200 | 1,199 |
| Empleados | 1,200 | 1,199 |
| Ventas | 1,500 | 1,494 |
| Envíos | 1,200 | 1,192 |

La bitácora debe contener 17 errores: tres errores directos de entidades, seis
ventas inválidas o con dependencias ausentes y ocho envíos inválidos o cuya
venta no pudo migrarse. El bloque debe mostrar 6,283 registros correctos.

## Actividades sugeridas

1. Identificar las dependencias funcionales y anomalías del modelo `legacy`.
2. Dibujar el diagrama entidad-relación del modelo normalizado.
3. Ejecutar la migración y explicar el orden elegido para las tablas.
4. Consultar la bitácora y corregir tres registros en el origen.
5. Volver a ejecutar la migración y comprobar su idempotencia.
6. Comparar conteos del origen, destino y bitácora.
7. Agregar un nuevo catálogo, por ejemplo `moneda`, y adaptar la migración.
