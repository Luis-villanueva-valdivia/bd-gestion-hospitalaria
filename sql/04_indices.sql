-- ============================================================
-- Proyecto: Sistema de gestión hospitalaria y citas médicas
-- Archivo:  04_indices.sql
-- Contenido: 4 índices adicionales con EXPLAIN antes y después
-- Ejecutar después de: 01_ddl.sql, 02_dml.sql y 03_consultas.sql
-- ============================================================
-- Índices que ya existen y que NO se repiten aquí:
--   * PK de cada tabla (PRIMARY).
--   * UNIQUE: correo de paciente y médico, cédula, nombre de
--     especialidad, código de diagnóstico, consulta.id_cita.
--   * Índices que InnoDB crea solo para las FK. En cita:
--       fk_cita_paciente            (id_paciente)
--       fk_cita_especialidad        (id_especialidad)
--       fk_cita_medico_especialidad (id_medico, id_especialidad)
--     La FK simple a medico usa este último, porque id_medico
--     es su primera columna.
--
-- Los índices nuevos son COMPUESTOS o están sobre columnas que no
-- tenían índice. La clave es el orden: primero la columna que se
-- compara con "=" y después la del rango o del ORDER BY.
--
-- Cómo leer el EXPLAIN:
--   type  -> cómo se lee la tabla. De peor a mejor:
--            ALL (toda la tabla) > index > range > ref > eq_ref > const
--   key   -> índice que eligió MySQL (NULL = ninguno)
--   rows  -> filas que MySQL calcula que va a examinar
--   Extra -> "Using filesort": ordena aparte, después de leer.
--            "Using index": todo sale del índice, no lee la tabla.
--            "Using index condition": filtra dentro del índice.
--
-- Nota: con pocos datos de prueba MySQL puede preferir leer toda
-- la tabla aunque exista un índice; el análisis completo está en
-- docs/05_optimizacion/optimizacion.md.
-- ============================================================

USE gestion_hospitalaria;

-- Actualiza las estadísticas para que el EXPLAIN de "antes"
-- calcule con los datos que acaba de cargar 02_dml.sql.
ANALYZE TABLE cita, paciente;


-- ============================================================
-- Índice 1 · idx_cita_medico_inicio (id_medico, fecha_hora_inicio)
-- Para: consulta 04 (agenda de un médico para una fecha) y la
--       consulta 07 (médicos sin citas en un periodo).
-- Por qué: la consulta filtra id_medico = ? (igualdad) y un rango
--       de fecha_hora_inicio, y ordena por fecha_hora_inicio.
--       El índice de la FK (id_medico, id_especialidad) solo sirve
--       para encontrar al médico: luego revisa TODAS sus citas y
--       las ordena aparte. Con (id_medico, fecha_hora_inicio) llega
--       directo a las citas de ese día, ya ordenadas.
-- ============================================================
SET @id_medico = 3;
SET @fecha = '2026-11-04';

-- ANTES: type = ref con fk_cita_medico_especialidad, rows = 11,
--        Extra = Using where; Using filesort
EXPLAIN
SELECT
    c.id_cita,
    c.fecha_hora_inicio,
    c.fecha_hora_fin,
    c.estado,
    c.motivo,
    CONCAT_WS(' ', p.nombres, p.apellido_paterno, p.apellido_materno)
        AS paciente,
    e.nombre AS especialidad
FROM cita AS c
INNER JOIN paciente AS p
    ON p.id_paciente = c.id_paciente
INNER JOIN especialidad AS e
    ON e.id_especialidad = c.id_especialidad
WHERE c.id_medico = @id_medico
  AND c.fecha_hora_inicio >= @fecha
  AND c.fecha_hora_inicio < DATE_ADD(@fecha, INTERVAL 1 DAY)
ORDER BY c.fecha_hora_inicio ASC;

CREATE INDEX idx_cita_medico_inicio
    ON cita (id_medico, fecha_hora_inicio);

-- DESPUÉS: type = range con idx_cita_medico_inicio, rows = 2,
--          Extra = Using index condition (ya no hay filesort)
EXPLAIN
SELECT
    c.id_cita,
    c.fecha_hora_inicio,
    c.fecha_hora_fin,
    c.estado,
    c.motivo,
    CONCAT_WS(' ', p.nombres, p.apellido_paterno, p.apellido_materno)
        AS paciente,
    e.nombre AS especialidad
FROM cita AS c
INNER JOIN paciente AS p
    ON p.id_paciente = c.id_paciente
INNER JOIN especialidad AS e
    ON e.id_especialidad = c.id_especialidad
WHERE c.id_medico = @id_medico
  AND c.fecha_hora_inicio >= @fecha
  AND c.fecha_hora_inicio < DATE_ADD(@fecha, INTERVAL 1 DAY)
ORDER BY c.fecha_hora_inicio ASC;


-- ============================================================
-- Índice 2 · idx_cita_paciente_inicio (id_paciente, fecha_hora_inicio)
-- Para: consulta 03 (citas de un paciente en un rango de fechas),
--       que es el historial del paciente.
-- Por qué: mismo patrón que el índice 1, pero por paciente.
--       Con el índice de la FK (id_paciente) MySQL encuentra todas
--       las citas del paciente, descarta las que están fuera del
--       rango y luego las ordena. Con el compuesto solo lee las del
--       rango y en orden.
-- Ojo: este índice empieza con id_paciente, así que también sirve
--       para la FK fk_cita_paciente. Por eso MySQL BORRA solo el
--       índice fk_cita_paciente que había creado para la FK (ya no
--       hace falta) y no quedan dos índices repetidos.
-- ============================================================
SET @id_paciente = 1;
SET @fecha_inicio = '2026-11-01';
SET @fecha_fin = '2026-11-30';

-- ANTES: type = ref con fk_cita_paciente, rows = 6,
--        Extra = Using where; Using filesort
EXPLAIN
SELECT
    c.id_cita,
    c.fecha_hora_inicio,
    c.fecha_hora_fin,
    c.estado,
    c.motivo,
    CONCAT_WS(' ', m.nombres, m.apellido_paterno, m.apellido_materno)
        AS medico,
    e.nombre AS especialidad
FROM cita AS c
INNER JOIN medico AS m
    ON m.id_medico = c.id_medico
INNER JOIN especialidad AS e
    ON e.id_especialidad = c.id_especialidad
WHERE c.id_paciente = @id_paciente
  AND c.fecha_hora_inicio >= @fecha_inicio
  AND c.fecha_hora_inicio < DATE_ADD(@fecha_fin, INTERVAL 1 DAY)
ORDER BY c.fecha_hora_inicio ASC;

CREATE INDEX idx_cita_paciente_inicio
    ON cita (id_paciente, fecha_hora_inicio);

-- DESPUÉS: type = range con idx_cita_paciente_inicio, rows = 4,
--          Extra = Using index condition (ya no hay filesort)
EXPLAIN
SELECT
    c.id_cita,
    c.fecha_hora_inicio,
    c.fecha_hora_fin,
    c.estado,
    c.motivo,
    CONCAT_WS(' ', m.nombres, m.apellido_paterno, m.apellido_materno)
        AS medico,
    e.nombre AS especialidad
FROM cita AS c
INNER JOIN medico AS m
    ON m.id_medico = c.id_medico
INNER JOIN especialidad AS e
    ON e.id_especialidad = c.id_especialidad
WHERE c.id_paciente = @id_paciente
  AND c.fecha_hora_inicio >= @fecha_inicio
  AND c.fecha_hora_inicio < DATE_ADD(@fecha_fin, INTERVAL 1 DAY)
ORDER BY c.fecha_hora_inicio ASC;


-- ============================================================
-- Índice 3 · idx_cita_inicio (fecha_hora_inicio)
-- Para: consulta 06 (pacientes con más de tres citas en un periodo)
--       y, en general, cualquier filtro por periodo sin paciente ni
--       médico fijo (reportes por mes).
-- Por qué: la consulta 06 filtra solo por rango de fechas. Los
--       índices 1 y 2 empiezan por médico o paciente, así que no
--       sirven para buscar solo por fecha (regla del prefijo
--       izquierdo). Sin este índice MySQL lee las 59 citas.
-- ============================================================
SET @fecha_inicio = '2026-10-01';
SET @fecha_fin = '2026-10-31';

-- ANTES: type = index en cita: recorre COMPLETO el índice
--        idx_cita_paciente_inicio, rows = 59 (todas las citas).
--        No puede saltar a octubre porque la fecha es su 2.ª columna.
EXPLAIN
SELECT
    p.id_paciente,
    CONCAT_WS(' ', p.nombres, p.apellido_paterno, p.apellido_materno)
        AS paciente,
    COUNT(c.id_cita) AS total_citas
FROM paciente AS p
INNER JOIN cita AS c
    ON c.id_paciente = p.id_paciente
WHERE c.fecha_hora_inicio >= @fecha_inicio
  AND c.fecha_hora_inicio < DATE_ADD(@fecha_fin, INTERVAL 1 DAY)
GROUP BY
    p.id_paciente,
    p.nombres,
    p.apellido_paterno,
    p.apellido_materno
HAVING COUNT(c.id_cita) > 3
ORDER BY total_citas DESC, paciente ASC;

CREATE INDEX idx_cita_inicio
    ON cita (fecha_hora_inicio);

-- DESPUÉS: type = range con idx_cita_inicio, rows = 15
--          (solo las citas de octubre)
--          El "Using temporary; Using filesort" sigue: es del
--          GROUP BY y del ORDER BY por total_citas, que se calcula
--          después de agrupar; ningún índice lo puede evitar.
EXPLAIN
SELECT
    p.id_paciente,
    CONCAT_WS(' ', p.nombres, p.apellido_paterno, p.apellido_materno)
        AS paciente,
    COUNT(c.id_cita) AS total_citas
FROM paciente AS p
INNER JOIN cita AS c
    ON c.id_paciente = p.id_paciente
WHERE c.fecha_hora_inicio >= @fecha_inicio
  AND c.fecha_hora_inicio < DATE_ADD(@fecha_fin, INTERVAL 1 DAY)
GROUP BY
    p.id_paciente,
    p.nombres,
    p.apellido_paterno,
    p.apellido_materno
HAVING COUNT(c.id_cita) > 3
ORDER BY total_citas DESC, paciente ASC;


-- ============================================================
-- Índice 4 · idx_paciente_apellidos
--            (apellido_paterno, apellido_materno, nombres)
-- Para: buscar un paciente por apellido en recepción y la
--       consulta 01 (directorio ordenado por apellido).
-- Por qué: paciente no tenía ningún índice sobre el nombre; buscar
--       "Balam" obligaba a leer toda la tabla. El orden de las
--       columnas es el mismo del ORDER BY de la consulta 01.
-- ============================================================
SET @apellido = 'Balam';

-- ANTES: type = ALL (key = NULL), rows = 18, Extra = Using where
EXPLAIN
SELECT
    p.id_paciente,
    p.nombres,
    p.apellido_paterno,
    p.apellido_materno,
    p.telefono
FROM paciente AS p
WHERE p.apellido_paterno = @apellido;

CREATE INDEX idx_paciente_apellidos
    ON paciente (apellido_paterno, apellido_materno, nombres);

-- DESPUÉS: type = ref con idx_paciente_apellidos, rows = 1
EXPLAIN
SELECT
    p.id_paciente,
    p.nombres,
    p.apellido_paterno,
    p.apellido_materno,
    p.telefono
FROM paciente AS p
WHERE p.apellido_paterno = @apellido;

-- Consulta 01 tal cual: con solo 18 pacientes MySQL sigue
-- prefiriendo leer la tabla y ordenar (ALL + filesort), porque
-- recorrer el índice y luego ir a la tabla por cada fila cuesta
-- más. Con miles de pacientes, o con LIMIT, sí usaría el índice.
EXPLAIN
SELECT
    p.id_paciente,
    p.nombres,
    p.apellido_paterno,
    p.apellido_materno,
    p.fecha_nacimiento,
    p.telefono,
    p.correo,
    p.activo
FROM paciente AS p
ORDER BY
    p.apellido_paterno ASC,
    p.apellido_materno ASC,
    p.nombres ASC;


-- ============================================================
-- Resumen: índices de cita y paciente después de este script.
-- fk_cita_paciente ya no aparece: lo reemplazó
-- idx_cita_paciente_inicio (ver índice 2).
-- ============================================================
SHOW INDEX FROM cita;
SHOW INDEX FROM paciente;
