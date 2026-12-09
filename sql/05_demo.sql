-- ============================================================
-- Proyecto: Sistema de gestión hospitalaria y citas médicas
-- Archivo:  05_demo.sql
-- Contenido: recorrido guiado para demostrar las reglas del sistema
-- Ejecutar después de: 01_ddl.sql, 02_dml.sql, 03_consultas.sql
--                    y 04_indices.sql
-- ============================================================
-- Duración estimada: 3 a 5 minutos. Todos los datos son ficticios.
-- 01_ddl.sql elimina y recrea la base. Este guion agrega registros;
-- no lo ejecutes varias veces sobre la misma carga de demostración.
-- Los errores esperados se capturan para que el script continúe.

USE gestion_hospitalaria;

-- ============================================================
-- PASO 1. Crear una especialidad, un médico y un paciente nuevos.
-- Los valores únicos se generan para evitar colisiones al repetir
-- la preparación de la base desde 01_ddl.sql y 02_dml.sql.
-- ============================================================
SET @marca_demo = LEFT(REPLACE(UUID(), '-', ''), 10);
SET @nombre_especialidad_demo = CONCAT('Medicina Familiar Demo ', @marca_demo);
SET @correo_medico_demo = CONCAT('medico.', @marca_demo, '@hospital.example');
SET @correo_paciente_demo = CONCAT('paciente.', @marca_demo, '@correo.example');
SET @cedula_demo = CONCAT('DEMO', @marca_demo);

SELECT COALESCE(MAX(id_especialidad), 0) + 1 INTO @id_especialidad_demo
FROM especialidad;
SELECT COALESCE(MAX(id_medico), 0) + 1 INTO @id_medico_demo FROM medico;
SELECT COALESCE(MAX(id_paciente), 0) + 1 INTO @id_paciente_demo FROM paciente;

INSERT INTO especialidad (id_especialidad, nombre, descripcion)
VALUES (@id_especialidad_demo, @nombre_especialidad_demo,
        'Especialidad ficticia creada para la demostración');

INSERT INTO medico (id_medico, nombres, apellido_paterno, apellido_materno,
                    cedula_profesional, telefono, correo, activo)
VALUES (@id_medico_demo, 'Daniel', 'Demo', 'Hospital', @cedula_demo,
        '9995552001', @correo_medico_demo, TRUE);

INSERT INTO medico_especialidad (id_medico, id_especialidad)
VALUES (@id_medico_demo, @id_especialidad_demo);

INSERT INTO paciente (id_paciente, nombres, apellido_paterno, apellido_materno,
                      fecha_nacimiento, telefono, correo, direccion, activo)
VALUES (@id_paciente_demo, 'Alex', 'Prueba', 'Demo', '1990-04-15',
        '9995552002', @correo_paciente_demo,
        'Dirección ficticia para demostración', TRUE);

SELECT 'PASO 1 · Registros nuevos' AS demostracion,
       @id_especialidad_demo AS id_especialidad,
       @nombre_especialidad_demo AS especialidad,
       @id_medico_demo AS id_medico,
       @id_paciente_demo AS id_paciente;

-- ============================================================
-- PASO 2. Programar dos citas no traslapadas para el nuevo médico.
-- La primera se atenderá y la segunda se cancelará.
-- ============================================================
SELECT COALESCE(MAX(id_cita), 0) + 1 INTO @id_cita_atendida_demo FROM cita;
SET @id_cita_cancelada_demo = @id_cita_atendida_demo + 1;

INSERT INTO cita (id_cita, id_paciente, id_medico, id_especialidad,
                  fecha_hora_inicio, fecha_hora_fin, motivo, estado)
VALUES (@id_cita_atendida_demo, @id_paciente_demo, @id_medico_demo,
        @id_especialidad_demo, '2026-12-21 09:00:00', '2026-12-21 09:30:00',
        'Consulta general de demostración', 'programada');

INSERT INTO cita (id_cita, id_paciente, id_medico, id_especialidad,
                  fecha_hora_inicio, fecha_hora_fin, motivo, estado)
VALUES (@id_cita_cancelada_demo, @id_paciente_demo, @id_medico_demo,
        @id_especialidad_demo, '2026-12-21 10:00:00', '2026-12-21 10:30:00',
        'Cita adicional para demostrar la cancelación', 'programada');

SELECT 'PASO 2 · Citas programadas' AS demostracion,
       id_cita, fecha_hora_inicio, fecha_hora_fin, estado
FROM cita
WHERE id_cita IN (@id_cita_atendida_demo, @id_cita_cancelada_demo)
ORDER BY fecha_hora_inicio;

-- ============================================================
-- PASO 3. Intentar una cita traslapada.
-- El trigger envía SQLSTATE 45000; el handler captura el mensaje.
-- La cita que se intenta insertar no debe quedar almacenada.
-- ============================================================
DELIMITER //
CREATE PROCEDURE demo_intentar_traslape(
    IN p_id_paciente INT UNSIGNED,
    IN p_id_medico INT UNSIGNED,
    IN p_id_especialidad INT UNSIGNED
)
BEGIN
    DECLARE v_mensaje VARCHAR(255);
    DECLARE v_rechazado BOOLEAN DEFAULT FALSE;
    DECLARE CONTINUE HANDLER FOR SQLSTATE '45000'
    BEGIN
        SET v_rechazado = TRUE;
        GET STACKED DIAGNOSTICS CONDITION 1 v_mensaje = MESSAGE_TEXT;
        SELECT 'PASO 3 · ERROR ESPERADO: el trigger rechazó el traslape' AS resultado,
               v_mensaje AS mensaje;
    END;

    INSERT INTO cita (id_paciente, id_medico, id_especialidad,
                      fecha_hora_inicio, fecha_hora_fin, motivo, estado)
    VALUES (p_id_paciente, p_id_medico, p_id_especialidad,
            '2026-12-21 09:15:00', '2026-12-21 09:45:00',
            'Intento deliberado de traslape', 'programada');

    IF v_rechazado = FALSE THEN
        SELECT 'ERROR: el trigger no rechazó la cita traslapada' AS resultado;
    END IF;
END//
DELIMITER ;

CALL demo_intentar_traslape(@id_paciente_demo, @id_medico_demo,
                            @id_especialidad_demo);
DROP PROCEDURE demo_intentar_traslape;

-- ============================================================
-- PASO 4. Cambiar el estado de las citas: una atendida y otra cancelada.
-- No se modifican horarios, por lo que el trigger permite los cambios.
-- ============================================================
UPDATE cita SET estado = 'atendida' WHERE id_cita = @id_cita_atendida_demo;
UPDATE cita SET estado = 'cancelada' WHERE id_cita = @id_cita_cancelada_demo;

SELECT 'PASO 4 · Estados actualizados' AS demostracion,
       id_cita, motivo, estado
FROM cita
WHERE id_cita IN (@id_cita_atendida_demo, @id_cita_cancelada_demo)
ORDER BY id_cita;

-- ============================================================
-- PASO 5. Registrar la consulta y asociar dos diagnósticos existentes.
-- ============================================================
SELECT COALESCE(MAX(id_consulta), 0) + 1 INTO @id_consulta_demo FROM consulta;

INSERT INTO consulta (id_consulta, id_cita, fecha_hora_consulta, notas, tratamiento)
VALUES (@id_consulta_demo, @id_cita_atendida_demo, '2026-12-21 09:00:00',
        'Consulta ficticia de demostración. Paciente acude a revisión general.',
        'Se indican medidas generales y seguimiento según evolución.');

-- Z00.0: Examen médico general.
INSERT INTO consulta_diagnostico (id_consulta, id_diagnostico)
SELECT @id_consulta_demo, id_diagnostico FROM diagnostico WHERE codigo = 'Z00.0';
-- R51: Cefalea.
INSERT INTO consulta_diagnostico (id_consulta, id_diagnostico)
SELECT @id_consulta_demo, id_diagnostico FROM diagnostico WHERE codigo = 'R51';

SELECT 'PASO 5 · Consulta y diagnósticos registrados' AS demostracion,
       co.id_consulta, co.id_cita, co.fecha_hora_consulta, co.notas,
       co.tratamiento, d.codigo, d.nombre AS diagnostico
FROM consulta AS co
INNER JOIN consulta_diagnostico AS cd ON cd.id_consulta = co.id_consulta
INNER JOIN diagnostico AS d ON d.id_diagnostico = cd.id_diagnostico
WHERE co.id_consulta = @id_consulta_demo
ORDER BY d.codigo;

-- ============================================================
-- PASO 6. Intentar una segunda consulta para la misma cita.
-- uq_consulta_cita debe rechazarla con SQLSTATE 23000.
-- ============================================================
DELIMITER //
CREATE PROCEDURE demo_intentar_consulta_duplicada(IN p_id_cita INT UNSIGNED)
BEGIN
    DECLARE v_mensaje VARCHAR(255);
    DECLARE v_rechazado BOOLEAN DEFAULT FALSE;
    DECLARE CONTINUE HANDLER FOR SQLSTATE '23000'
    BEGIN
        SET v_rechazado = TRUE;
        GET STACKED DIAGNOSTICS CONDITION 1 v_mensaje = MESSAGE_TEXT;
        SELECT 'PASO 6 · ERROR ESPERADO: UNIQUE impidió duplicar la consulta' AS resultado,
               v_mensaje AS mensaje;
    END;

    INSERT INTO consulta (id_cita, fecha_hora_consulta, notas, tratamiento)
    VALUES (p_id_cita, '2026-12-21 09:05:00',
            'Este registro duplicado no debe guardarse.', 'No aplica');

    IF v_rechazado = FALSE THEN
        SELECT 'ERROR: se permitió una segunda consulta para la misma cita' AS resultado;
    END IF;
END//
DELIMITER ;

CALL demo_intentar_consulta_duplicada(@id_cita_atendida_demo);
DROP PROCEDURE demo_intentar_consulta_duplicada;

-- ============================================================
-- PASO 7. Consultas de muestra por nivel y agenda del médico nuevo.
-- Básico: historial del paciente. Intermedio: conteo por estado.
-- Avanzado: indicadores por médico. También se consulta su agenda.
-- ============================================================

-- 7.1 · Nivel básico: historial del paciente nuevo.
SELECT c.id_cita, c.fecha_hora_inicio, c.fecha_hora_fin, c.estado, c.motivo,
       CONCAT_WS(' ', m.nombres, m.apellido_paterno, m.apellido_materno) AS medico,
       e.nombre AS especialidad
FROM cita AS c
INNER JOIN medico AS m ON m.id_medico = c.id_medico
INNER JOIN especialidad AS e ON e.id_especialidad = c.id_especialidad
WHERE c.id_paciente = @id_paciente_demo
ORDER BY c.fecha_hora_inicio;

-- Agenda del médico nuevo para el día de demostración.
SELECT c.id_cita, c.fecha_hora_inicio, c.fecha_hora_fin, c.estado, c.motivo,
       CONCAT_WS(' ', p.nombres, p.apellido_paterno, p.apellido_materno) AS paciente,
       e.nombre AS especialidad
FROM cita AS c
INNER JOIN paciente AS p ON p.id_paciente = c.id_paciente
INNER JOIN especialidad AS e ON e.id_especialidad = c.id_especialidad
WHERE c.id_medico = @id_medico_demo
  AND c.fecha_hora_inicio >= '2026-12-21 00:00:00'
  AND c.fecha_hora_inicio < '2026-12-22 00:00:00'
ORDER BY c.fecha_hora_inicio;

-- 7.2 · Nivel intermedio: total de citas por especialidad y estado.
SELECT e.nombre AS especialidad, c.estado, COUNT(*) AS total_citas
FROM cita AS c
INNER JOIN especialidad AS e ON e.id_especialidad = c.id_especialidad
GROUP BY e.id_especialidad, e.nombre, c.estado
ORDER BY e.nombre, c.estado;

-- 7.3 · Nivel avanzado: indicadores de citas por médico.
SELECT m.id_medico,
       CONCAT_WS(' ', m.nombres, m.apellido_paterno, m.apellido_materno) AS medico,
       SUM(CASE WHEN c.estado = 'atendida' THEN 1 ELSE 0 END) AS citas_atendidas,
       SUM(CASE WHEN c.estado = 'cancelada' THEN 1 ELSE 0 END) AS citas_canceladas,
       SUM(CASE WHEN c.estado = 'programada' THEN 1 ELSE 0 END) AS citas_pendientes,
       COUNT(c.id_cita) AS total_citas
FROM medico AS m
LEFT JOIN cita AS c ON c.id_medico = m.id_medico
WHERE m.id_medico = @id_medico_demo
GROUP BY m.id_medico, m.nombres, m.apellido_paterno, m.apellido_materno;

-- ============================================================
-- FIN DE LA DEMOSTRACIÓN
-- Esperado: 1 especialidad, 1 médico, 1 paciente; 1 cita atendida
-- y 1 cancelada; el trigger rechaza el traslape; 1 consulta con
-- 2 diagnósticos; UNIQUE impide una segunda consulta para la cita;
-- se muestran historial, agenda e indicadores.
-- ============================================================
