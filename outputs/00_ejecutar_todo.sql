\set ON_ERROR_STOP on

\echo '1/4 Creando y poblando la base desnormalizada...'
\ir 01_base_desnormalizada.sql

\echo '2/4 Creando la base normalizada...'
\ir 02_base_normalizada.sql

\echo '3/4 Migrando datos con cursores...'
\ir 03_migracion_cursor.sql

\echo '4/4 Ejecutando validaciones...'
\ir 04_validaciones.sql

\echo 'Práctica ejecutada correctamente.'

