-- ============================================================
-- Proyecto: Sistema de gestión hospitalaria y citas médicas
-- Archivo:  03_consultas.sql
-- Contenido: 10 consultas obligatorias en niveles graduales
-- Ejecutar después de: 01_ddl.sql y 02_dml.sql
-- ============================================================
-- Los valores de filtro se declaran con SET @... al inicio de
-- cada consulta para poder cambiarlos fácilmente durante la demo.
-- Las fechas de ejemplo corresponden a los datos ficticios de
-- septiembre 2026 a enero 2027 cargados en 02_dml.sql.
-- ============================================================

USE gestion_hospitalaria;


-- ============================================================
-- Consulta 01 · Nivel: básico
-- Qué resuelve: muestra el directorio de pacientes ordenado por apellido.
-- Técnica: SELECT + ORDER BY.
-- Por qué: ORDER BY organiza los resultados por apellido paterno,
--          apellido materno y nombres para facilitar su consulta.
-- ============================================================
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
-- Consulta 02 · Nivel: básico
-- Qué resuelve: lista los médicos adscritos a una especialidad.
-- Técnica: JOIN + WHERE.
-- Por qué: medico_especialidad relaciona médicos y especialidades;
--          el filtro permite consultar una especialidad específica.
-- ============================================================
SET @id_especialidad = 1;

SELECT
    m.id_medico,
    CONCAT_WS(' ', m.nombres, m.apellido_paterno, m.apellido_materno)
        AS medico,
    m.cedula_profesional,
    e.nombre AS especialidad,
    m.telefono,
    m.correo,
    m.activo
FROM medico AS m
INNER JOIN medico_especialidad AS me
    ON me.id_medico = m.id_medico
INNER JOIN especialidad AS e
    ON e.id_especialidad = me.id_especialidad
WHERE me.id_especialidad = @id_especialidad
ORDER BY m.apellido_paterno ASC, m.nombres ASC;


-- ============================================================
-- Consulta 03 · Nivel: básico
-- Qué resuelve: muestra las citas de un paciente en un rango de fechas.
-- Técnica: JOIN + WHERE + ORDER BY.
-- Por qué: las uniones agregan el médico y la especialidad de cada cita;
--          el rango permite revisar el historial del paciente por periodo.
-- ============================================================
SET @id_paciente = 1;
SET @fecha_inicio = '2026-11-01';
SET @fecha_fin = '2026-11-30';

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
-- Consulta 04 · Nivel: intermedio
-- Qué resuelve: muestra la agenda de un médico para una fecha.
-- Técnica: JOIN + WHERE + ORDER BY.
-- Por qué: el filtro por médico y día permite consultar su agenda;
--          el orden cronológico facilita revisar sus horarios.
-- ============================================================
SET @id_medico = 3;
SET @fecha = '2026-11-04';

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
-- Consulta 05 · Nivel: intermedio
-- Qué resuelve: consulta las citas según una especialidad y un estado.
-- Técnica: JOIN + WHERE.
-- Por qué: permite acotar las citas por dos criterios de negocio
--          sin tener que revisar todas las citas registradas.
-- ============================================================
SET @id_especialidad = 1;
SET @estado = 'atendida';

SELECT
    c.id_cita,
    c.fecha_hora_inicio,
    c.fecha_hora_fin,
    c.estado,
    CONCAT_WS(' ', p.nombres, p.apellido_paterno, p.apellido_materno)
        AS paciente,
    CONCAT_WS(' ', m.nombres, m.apellido_paterno, m.apellido_materno)
        AS medico,
    e.nombre AS especialidad
FROM cita AS c
INNER JOIN paciente AS p
    ON p.id_paciente = c.id_paciente
INNER JOIN medico AS m
    ON m.id_medico = c.id_medico
INNER JOIN especialidad AS e
    ON e.id_especialidad = c.id_especialidad
WHERE c.id_especialidad = @id_especialidad
  AND c.estado = @estado
ORDER BY c.fecha_hora_inicio ASC;


-- ============================================================
-- Consulta 06 · Nivel: intermedio
-- Qué resuelve: encuentra pacientes con más de tres citas en un periodo.
-- Técnica: JOIN + GROUP BY + HAVING.
-- Por qué: HAVING filtra después de agrupar; WHERE no puede filtrar
--          directamente el resultado de COUNT(*).
-- ============================================================
SET @fecha_inicio = '2026-10-01';
SET @fecha_fin = '2026-10-31';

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
-- Consulta 07 · Nivel: intermedio
-- Qué resuelve: encuentra médicos que no tienen citas en un periodo.
-- Técnica: LEFT JOIN + IS NULL.
-- Por qué: LEFT JOIN conserva todos los médicos; al filtrar las filas
--          sin coincidencia se identifican quienes no tienen citas.
--          Las condiciones de fecha van en ON para no convertir el
--          LEFT JOIN en un INNER JOIN.
-- ============================================================
SET @fecha_inicio = '2026-12-01';
SET @fecha_fin = '2026-12-31';

SELECT
    m.id_medico,
    CONCAT_WS(' ', m.nombres, m.apellido_paterno, m.apellido_materno)
        AS medico,
    m.cedula_profesional
FROM medico AS m
LEFT JOIN cita AS c
    ON c.id_medico = m.id_medico
   AND c.fecha_hora_inicio >= @fecha_inicio
   AND c.fecha_hora_inicio < DATE_ADD(@fecha_fin, INTERVAL 1 DAY)
WHERE c.id_cita IS NULL
ORDER BY m.apellido_paterno ASC, m.nombres ASC;


-- ============================================================
-- Consulta 08 · Nivel: avanzado
-- Qué resuelve: muestra los diagnósticos más frecuentes en las consultas.
-- Técnica: JOIN + GROUP BY + ORDER BY.
-- Por qué: la tabla asociativa permite contar cuántas consultas tienen
--          cada diagnóstico y ordenar de mayor a menor frecuencia.
-- ============================================================
SELECT
    d.id_diagnostico,
    d.codigo,
    d.nombre AS diagnostico,
    COUNT(cd.id_diagnostico) AS frecuencia
FROM consulta_diagnostico AS cd
INNER JOIN diagnostico AS d
    ON d.id_diagnostico = cd.id_diagnostico
GROUP BY
    d.id_diagnostico,
    d.codigo,
    d.nombre
ORDER BY frecuencia DESC, d.codigo ASC;


-- ============================================================
-- Consulta 09 · Nivel: avanzado
-- Qué resuelve: cuenta las citas atendidas, canceladas y programadas
--               (pendientes) de cada médico.
-- Técnica: LEFT JOIN + GROUP BY + agregación condicional.
-- Por qué: los CASE cuentan cada estado por separado y LEFT JOIN
--          también muestra médicos que todavía no tienen citas.
-- ============================================================
SELECT
    m.id_medico,
    CONCAT_WS(' ', m.nombres, m.apellido_paterno, m.apellido_materno)
        AS medico,
    SUM(CASE WHEN c.estado = 'atendida' THEN 1 ELSE 0 END)
        AS citas_atendidas,
    SUM(CASE WHEN c.estado = 'cancelada' THEN 1 ELSE 0 END)
        AS citas_canceladas,
    SUM(CASE WHEN c.estado = 'programada' THEN 1 ELSE 0 END)
        AS citas_pendientes,
    COUNT(c.id_cita) AS total_citas
FROM medico AS m
LEFT JOIN cita AS c
    ON c.id_medico = m.id_medico
GROUP BY
    m.id_medico,
    m.nombres,
    m.apellido_paterno,
    m.apellido_materno
ORDER BY m.apellido_paterno ASC, m.nombres ASC;


-- ============================================================
-- Consulta 10 · Nivel: avanzado
-- Qué resuelve: genera un reporte mensual de citas por especialidad.
-- Técnica: JOIN + GROUP BY + agregación condicional.
-- Por qué: agrupar por año, mes y especialidad permite comparar la
--          actividad mensual y desglosar las citas por estado.
-- ============================================================
SELECT
    YEAR(c.fecha_hora_inicio) AS anio,
    MONTH(c.fecha_hora_inicio) AS mes,
    e.id_especialidad,
    e.nombre AS especialidad,
    COUNT(c.id_cita) AS total_citas,
    SUM(CASE WHEN c.estado = 'atendida' THEN 1 ELSE 0 END)
        AS citas_atendidas,
    SUM(CASE WHEN c.estado = 'cancelada' THEN 1 ELSE 0 END)
        AS citas_canceladas,
    SUM(CASE WHEN c.estado = 'programada' THEN 1 ELSE 0 END)
        AS citas_pendientes
FROM cita AS c
INNER JOIN especialidad AS e
    ON e.id_especialidad = c.id_especialidad
GROUP BY
    YEAR(c.fecha_hora_inicio),
    MONTH(c.fecha_hora_inicio),
    e.id_especialidad,
    e.nombre
ORDER BY anio ASC, mes ASC, especialidad ASC;
