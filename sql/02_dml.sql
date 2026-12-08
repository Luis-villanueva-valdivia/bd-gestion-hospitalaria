-- ============================================================
-- Proyecto: Sistema de gestión hospitalaria y citas médicas
-- Archivo:  02_dml.sql
-- Contenido: datos de prueba ficticios (catálogos, pacientes,
--            médicos, citas, consultas y diagnósticos)
-- Ejecutar después de: 01_ddl.sql
-- ============================================================
-- Todos los nombres, teléfonos, correos y direcciones son INVENTADOS.
-- Los correos usan el dominio reservado .example (no existen).
--
-- Los datos están pensados para que las 10 consultas de
-- 03_consultas.sql devuelvan resultados:
--   * Citas de septiembre 2026 a enero 2027 (5 meses).
--     Hoy es 8 dic 2026: las citas pasadas están atendidas o
--     canceladas y las futuras programadas (o canceladas).
--   * La Dra. Chan (médico 2) tiene DOS especialidades
--     (Medicina General y Pediatría) y el Dr. Medina (médico 3)
--     también (Cardiología y Medicina General).
--   * Andrea Balam (paciente 1) tiene 4 citas en noviembre y
--     Jorge Canché (paciente 2) 4 en octubre  -> consulta 6 (HAVING).
--   * El Dr. Vázquez (médico 9) no tiene ninguna cita y la
--     Dra. Ramírez (médico 8) solo tiene citas en septiembre
--     -> consulta 7 (LEFT JOIN).
--   * Solo las citas ATENDIDAS tienen consulta; J06.9 e I10 son
--     los diagnósticos que más se repiten -> consulta 8.
--   * Ninguna cita (ni las canceladas) se traslapa con otra del mismo
--     médico. Las citas 31 y 32 se TOCAN en el borde (12:45), lo
--     cual no es traslape según la regla del equipo.
--   * Ernesto Solís (paciente 18) está dado de baja (activo = FALSE)
--     pero conserva su historial.
--
-- Los id se escriben explícitamente para que las consultas y
-- diagnósticos apunten a la cita correcta. El script se corre sobre
-- la base recién creada por 01_ddl.sql.
-- ============================================================

USE gestion_hospitalaria;

START TRANSACTION;


-- ------------------------------------------------------------
-- 1. especialidad (catálogo)
-- ------------------------------------------------------------
INSERT INTO especialidad (id_especialidad, nombre, descripcion) VALUES
    (1, 'Medicina General', 'Atención primaria, chequeos y padecimientos comunes'),
    (2, 'Cardiología', 'Diagnóstico y tratamiento de enfermedades del corazón'),
    (3, 'Pediatría', 'Atención médica de niñas, niños y adolescentes'),
    (4, 'Dermatología', 'Enfermedades de la piel, cabello y uñas'),
    (5, 'Ginecología', 'Salud del aparato reproductor femenino'),
    (6, 'Traumatología', 'Lesiones de huesos, músculos y articulaciones');

-- ------------------------------------------------------------
-- 2. diagnostico (catálogo estilo CIE-10)
-- ------------------------------------------------------------
INSERT INTO diagnostico (id_diagnostico, codigo, nombre) VALUES
    (1, 'J06.9', 'Infección aguda de las vías respiratorias superiores'),
    (2, 'J00', 'Rinofaringitis aguda (resfriado común)'),
    (3, 'I10', 'Hipertensión esencial (primaria)'),
    (4, 'E11.9', 'Diabetes mellitus tipo 2 sin complicaciones'),
    (5, 'E66.9', 'Obesidad, no especificada'),
    (6, 'K29.7', 'Gastritis, no especificada'),
    (7, 'A09', 'Diarrea y gastroenteritis de presunto origen infeccioso'),
    (8, 'R51', 'Cefalea'),
    (9, 'R07.4', 'Dolor torácico, no especificado'),
    (10, 'I48', 'Fibrilación y aleteo auricular'),
    (11, 'L70.0', 'Acné vulgar'),
    (12, 'L20.9', 'Dermatitis atópica, no especificada'),
    (13, 'N39.0', 'Infección de vías urinarias, sitio no especificado'),
    (14, 'Z34.9', 'Supervisión de embarazo normal, no especificado'),
    (15, 'M54.5', 'Lumbago no especificado'),
    (16, 'S93.4', 'Esguince y torcedura del tobillo'),
    (17, 'Z00.0', 'Examen médico general');

-- ------------------------------------------------------------
-- 3. medico
-- ------------------------------------------------------------
INSERT INTO medico (id_medico, nombres, apellido_paterno, apellido_materno,
                    cedula_profesional, telefono, correo) VALUES
    (1, 'Ricardo', 'Peraza', 'Cetina', 'CED1000001', '9995550101', 'ricardo.peraza@hospital.example'),
    (2, 'Mariana', 'Chan', 'Uc', 'CED1000002', '9995550102', 'mariana.chan@hospital.example'),
    (3, 'Héctor', 'Medina', 'Solís', 'CED1000003', '9995550103', 'hector.medina@hospital.example'),
    (4, 'Daniela', 'Pech', 'Canul', 'CED1000004', '9995550104', 'daniela.pech@hospital.example'),
    (5, 'Fernando', 'Aguilar', 'Ríos', 'CED1000005', '9995550105', 'fernando.aguilar@hospital.example'),
    (6, 'Lucía', 'Herrera', 'Novelo', 'CED1000006', '9995550106', 'lucia.herrera@hospital.example'),
    (7, 'Gabriel', 'Torres', 'May', 'CED1000007', '9995550107', 'gabriel.torres@hospital.example'),
    (8, 'Paola', 'Ramírez', 'Dzib', 'CED1000008', '9995550108', 'paola.ramirez@hospital.example'),
    (9, 'Arturo', 'Vázquez', NULL, 'CED1000009', '9995550109', 'arturo.vazquez@hospital.example');

-- ------------------------------------------------------------
-- 4. medico_especialidad (adscripciones, N:M)
-- ------------------------------------------------------------
INSERT INTO medico_especialidad (id_medico, id_especialidad) VALUES
    (1, 1),  -- Ricardo Peraza: Medicina General,
    (2, 1),  -- Mariana Chan: Medicina General,
    (2, 3),  -- Mariana Chan: Pediatría,
    (3, 2),  -- Héctor Medina: Cardiología,
    (3, 1),  -- Héctor Medina: Medicina General,
    (4, 3),  -- Daniela Pech: Pediatría,
    (5, 4),  -- Fernando Aguilar: Dermatología,
    (6, 5),  -- Lucía Herrera: Ginecología,
    (7, 6),  -- Gabriel Torres: Traumatología,
    (8, 4),  -- Paola Ramírez: Dermatología,
    (9, 2);  -- Arturo Vázquez: Cardiología

-- ------------------------------------------------------------
-- 5. paciente
-- ------------------------------------------------------------
INSERT INTO paciente (id_paciente, nombres, apellido_paterno, apellido_materno,
                      fecha_nacimiento, telefono, correo, direccion, activo) VALUES
    (1, 'Andrea', 'Balam', 'Koh', '1990-03-14', '9995551001', 'andrea.balam@correo.example', 'Calle 60 #101, Centro', TRUE),
    (2, 'Jorge', 'Canché', 'Poot', '1985-07-22', '9995551002', 'jorge.canche@correo.example', 'Calle 21 #45, Itzimná', TRUE),
    (3, 'Sofía', 'Estrada', 'Lara', '2015-11-02', '9995551003', NULL, 'Calle 33 #210, García Ginerés', TRUE),
    (4, 'Miguel', 'Ávila', 'Ku', '1972-01-30', '9995551004', 'miguel.avila@correo.example', 'Calle 50 #88, San Juan', TRUE),
    (5, 'Valeria', 'Ortiz', 'Cab', '1998-09-09', '9995551005', 'valeria.ortiz@correo.example', 'Calle 14 #32, Montes de Amé', TRUE),
    (6, 'Emilio', 'Zapata', 'Nah', '2018-05-17', NULL, NULL, 'Calle 8 #12, Francisco de Montejo', TRUE),
    (7, 'Carmen', 'Domínguez', 'Euán', '1960-12-05', '9995551007', 'carmen.dominguez@correo.example', 'Calle 42 #300, Pensiones', TRUE),
    (8, 'Raúl', 'Interián', NULL, '1979-04-18', '9995551008', 'raul.interian@correo.example', 'Calle 19 #77, Chuburná', TRUE),
    (9, 'Natalia', 'Fuentes', 'Pat', '1993-08-26', '9995551009', 'natalia.fuentes@correo.example', 'Calle 25 #150, Vista Alegre', TRUE),
    (10, 'Óscar', 'Gamboa', 'Tun', '1988-02-11', '9995551010', 'oscar.gamboa@correo.example', 'Calle 70 #9, Santiago', TRUE),
    (11, 'Fernanda', 'Lope', 'Moo', '2001-06-03', '9995551011', 'fernanda.lope@correo.example', 'Calle 55 #61, Mejorada', TRUE),
    (12, 'Iván', 'Rosado', 'Chi', '1967-10-27', '9995551012', NULL, 'Calle 12 #400, Caucel', TRUE),
    (13, 'Regina', 'Sosa', 'Uicab', '2012-01-19', '9995551013', NULL, 'Calle 31 #18, Los Pinos', TRUE),
    (14, 'Tomás', 'Cervera', 'Kú', '1955-03-08', '9995551014', 'tomas.cervera@correo.example', 'Calle 64 #233, Centro', TRUE),
    (15, 'Diana', 'Burgos', 'Pool', '1995-12-24', '9995551015', 'diana.burgos@correo.example', 'Calle 47 #5, Altabrisa', TRUE),
    (16, 'Luis', 'Navarrete', 'Cauich', '1982-09-15', '9995551016', 'luis.navarrete@correo.example', 'Calle 3 #140, Las Américas', TRUE),
    (17, 'Patricia', 'Cámara', 'Bacab', '1976-05-29', '9995551017', 'patricia.camara@correo.example', 'Calle 36 #95, Buenavista', TRUE),
    (18, 'Ernesto', 'Solís', 'Ek', '1949-11-11', '9995551018', NULL, 'Calle 9 #60, Chuminópolis', FALSE);

-- ------------------------------------------------------------
-- 6. cita
-- Duración de 30 min (45 min en cardiología).
-- ------------------------------------------------------------
INSERT INTO cita (id_cita, id_paciente, id_medico, id_especialidad,
                  fecha_hora_inicio, fecha_hora_fin, motivo, estado) VALUES
    -- Septiembre 2026
    (1, 2, 3, 2, '2026-09-02 09:00:00', '2026-09-02 09:45:00', 'Control de presión arterial', 'atendida'),
    (2, 4, 1, 1, '2026-09-03 10:00:00', '2026-09-03 10:30:00', 'Dolor de garganta y fiebre', 'atendida'),
    (3, 5, 5, 4, '2026-09-04 11:00:00', '2026-09-04 11:30:00', 'Granos en la cara', 'atendida'),
    (4, 9, 8, 4, '2026-09-08 16:00:00', '2026-09-08 16:30:00', 'Resequedad y comezón en brazos', 'atendida'),
    (5, 11, 8, 4, '2026-09-08 16:30:00', '2026-09-08 17:00:00', 'Revisión de lunar', 'atendida'),
    (6, 3, 4, 3, '2026-09-10 09:30:00', '2026-09-10 10:00:00', 'Tos y escurrimiento nasal', 'atendida'),
    (7, 7, 3, 2, '2026-09-15 12:00:00', '2026-09-15 12:45:00', 'Dolor en el pecho al caminar', 'atendida'),
    (8, 14, 1, 1, '2026-09-17 08:00:00', '2026-09-17 08:30:00', 'Chequeo general', 'cancelada'),
    (9, 15, 6, 5, '2026-09-22 10:00:00', '2026-09-22 10:30:00', 'Primer control prenatal', 'atendida'),
    (10, 18, 1, 1, '2026-09-24 09:00:00', '2026-09-24 09:30:00', 'Dolor de espalda baja', 'atendida'),
    (11, 8, 8, 4, '2026-09-29 17:00:00', '2026-09-29 17:30:00', 'Mancha en la espalda', 'cancelada'),
    -- Octubre 2026
    (12, 2, 1, 1, '2026-10-01 09:00:00', '2026-10-01 09:30:00', 'Revisión de glucosa', 'atendida'),
    (13, 2, 3, 2, '2026-10-08 09:00:00', '2026-10-08 09:45:00', 'Seguimiento de hipertensión', 'atendida'),
    (14, 2, 1, 1, '2026-10-15 09:00:00', '2026-10-15 09:30:00', 'Resultados de laboratorio', 'cancelada'),
    (15, 2, 1, 1, '2026-10-22 09:00:00', '2026-10-22 09:30:00', 'Resultados de laboratorio', 'atendida'),
    (16, 6, 2, 3, '2026-10-05 10:00:00', '2026-10-05 10:30:00', 'Diarrea desde hace dos días', 'atendida'),
    (17, 13, 4, 3, '2026-10-06 11:00:00', '2026-10-06 11:30:00', 'Fiebre y dolor de garganta', 'atendida'),
    (18, 10, 7, 6, '2026-10-07 12:00:00', '2026-10-07 12:30:00', 'Torcedura de tobillo jugando fútbol', 'atendida'),
    (19, 12, 3, 2, '2026-10-09 13:00:00', '2026-10-09 13:45:00', 'Palpitaciones', 'atendida'),
    (20, 17, 6, 5, '2026-10-13 10:00:00', '2026-10-13 10:30:00', 'Ardor al orinar', 'atendida'),
    (21, 16, 1, 1, '2026-10-14 08:30:00', '2026-10-14 09:00:00', 'Dolor de cabeza frecuente', 'atendida'),
    (22, 1, 5, 4, '2026-10-16 16:00:00', '2026-10-16 16:30:00', 'Revisión de piel', 'cancelada'),
    (23, 4, 2, 1, '2026-10-20 10:00:00', '2026-10-20 10:30:00', 'Ardor en el estómago', 'atendida'),
    (24, 3, 2, 3, '2026-10-21 10:30:00', '2026-10-21 11:00:00', 'Tos persistente', 'atendida'),
    (25, 15, 6, 5, '2026-10-27 10:00:00', '2026-10-27 10:30:00', 'Segundo control prenatal', 'atendida'),
    (26, 5, 7, 6, '2026-10-29 11:00:00', '2026-10-29 11:30:00', 'Dolor de rodilla', 'cancelada'),
    -- Noviembre 2026
    (27, 1, 1, 1, '2026-11-03 09:00:00', '2026-11-03 09:30:00', 'Malestar general y congestión', 'atendida'),
    (28, 1, 2, 1, '2026-11-10 09:00:00', '2026-11-10 09:30:00', 'Dolor abdominal', 'atendida'),
    (29, 1, 5, 4, '2026-11-17 16:00:00', '2026-11-17 16:30:00', 'Revisión de piel', 'atendida'),
    (30, 1, 1, 1, '2026-11-24 09:00:00', '2026-11-24 09:30:00', 'Seguimiento', 'atendida'),
    (31, 7, 3, 2, '2026-11-04 12:00:00', '2026-11-04 12:45:00', 'Resultados de prueba de esfuerzo', 'atendida'),
    (32, 14, 3, 1, '2026-11-04 12:45:00', '2026-11-04 13:15:00', 'Chequeo general', 'atendida'),
    (33, 9, 4, 3, '2026-11-05 10:00:00', '2026-11-05 10:30:00', 'Vacunación de su hija', 'cancelada'),
    (34, 11, 1, 1, '2026-11-06 08:00:00', '2026-11-06 08:30:00', 'Infección de garganta', 'atendida'),
    (35, 6, 4, 3, '2026-11-11 09:00:00', '2026-11-11 09:30:00', 'Resfriado', 'atendida'),
    (36, 8, 1, 1, '2026-11-12 10:00:00', '2026-11-12 10:30:00', 'Dolor de cabeza y presión alta', 'atendida'),
    (37, 10, 7, 6, '2026-11-13 12:00:00', '2026-11-13 12:30:00', 'Revisión de tobillo', 'atendida'),
    (38, 16, 5, 4, '2026-11-18 16:00:00', '2026-11-18 16:30:00', 'Acné en espalda', 'atendida'),
    (39, 17, 1, 1, '2026-11-19 11:00:00', '2026-11-19 11:30:00', 'Chequeo general', 'cancelada'),
    (40, 13, 2, 3, '2026-11-20 10:00:00', '2026-11-20 10:30:00', 'Dolor de estómago y diarrea', 'atendida'),
    (41, 12, 7, 6, '2026-11-25 13:00:00', '2026-11-25 13:30:00', 'Dolor de espalda baja', 'atendida'),
    (42, 15, 6, 5, '2026-11-26 10:00:00', '2026-11-26 10:30:00', 'Tercer control prenatal', 'cancelada'),
    -- Diciembre 2026
    (43, 4, 1, 1, '2026-12-01 09:00:00', '2026-12-01 09:30:00', 'Fiebre y tos', 'atendida'),
    (44, 2, 3, 2, '2026-12-03 09:00:00', '2026-12-03 09:45:00', 'Control de presión', 'atendida'),
    (45, 5, 5, 4, '2026-12-04 16:00:00', '2026-12-04 16:30:00', 'Seguimiento de acné', 'cancelada'),
    (46, 15, 6, 5, '2026-12-07 10:00:00', '2026-12-07 10:30:00', 'Tercer control prenatal (reagendado)', 'atendida'),
    (47, 1, 3, 2, '2026-12-10 09:00:00', '2026-12-10 09:45:00', 'Valoración cardiológica', 'programada'),
    (48, 3, 4, 3, '2026-12-10 10:00:00', '2026-12-10 10:30:00', 'Control de niño sano', 'programada'),
    (49, 7, 3, 2, '2026-12-14 12:00:00', '2026-12-14 12:45:00', 'Seguimiento de hipertensión', 'programada'),
    (50, 9, 6, 5, '2026-12-15 10:00:00', '2026-12-15 10:30:00', 'Revisión anual', 'programada'),
    (51, 11, 7, 6, '2026-12-16 11:00:00', '2026-12-16 11:30:00', 'Dolor de muñeca', 'programada'),
    (52, 16, 1, 1, '2026-12-17 08:30:00', '2026-12-17 09:00:00', 'Seguimiento de cefalea', 'programada'),
    (53, 8, 3, 2, '2026-12-17 12:00:00', '2026-12-17 12:45:00', 'Valoración por presión alta', 'programada'),
    (54, 13, 2, 3, '2026-12-18 10:00:00', '2026-12-18 10:30:00', 'Control de peso y talla', 'cancelada'),
    -- Enero 2027
    (55, 2, 1, 1, '2027-01-12 09:00:00', '2027-01-12 09:30:00', 'Control de glucosa', 'programada'),
    (56, 14, 3, 2, '2027-01-13 12:00:00', '2027-01-13 12:45:00', 'Electrocardiograma de control', 'programada'),
    (57, 6, 2, 3, '2027-01-14 10:00:00', '2027-01-14 10:30:00', 'Control de niño sano', 'programada'),
    (58, 17, 5, 4, '2027-01-15 16:00:00', '2027-01-15 16:30:00', 'Revisión de piel', 'programada'),
    (59, 15, 6, 5, '2027-01-19 10:00:00', '2027-01-19 10:30:00', 'Cuarto control prenatal', 'programada');

-- ------------------------------------------------------------
-- 7. consulta (solo para citas atendidas: 1 cita -> 0..1 consulta)
-- ------------------------------------------------------------
INSERT INTO consulta (id_consulta, id_cita, fecha_hora_consulta, notas, tratamiento) VALUES
    (1, 1, '2026-09-02 09:00:00', 'Paciente acude por: control de presión arterial', 'Losartán 50 mg cada 24 h; dieta baja en sodio'),
    (2, 2, '2026-09-03 10:00:00', 'Paciente acude por: dolor de garganta y fiebre', 'Paracetamol 500 mg cada 8 h por 3 días'),
    (3, 3, '2026-09-04 11:00:00', 'Paciente acude por: granos en la cara', 'Peróxido de benzoilo tópico por la noche'),
    (4, 4, '2026-09-08 16:00:00', 'Paciente acude por: resequedad y comezón en brazos', 'Crema emoliente dos veces al día'),
    (5, 5, '2026-09-08 16:30:00', 'Paciente acude por: revisión de lunar', 'Sin hallazgos; revisión anual'),
    (6, 6, '2026-09-10 09:30:00', 'Paciente acude por: tos y escurrimiento nasal', 'Lavados nasales con solución salina'),
    (7, 7, '2026-09-15 12:00:00', 'Paciente acude por: dolor en el pecho al caminar', 'Electrocardiograma y prueba de esfuerzo'),
    (8, 9, '2026-09-22 10:00:00', 'Paciente acude por: primer control prenatal', 'Ácido fólico diario; ultrasonido en 4 semanas'),
    (9, 10, '2026-09-24 09:00:00', 'Paciente acude por: dolor de espalda baja', 'Naproxeno 250 mg cada 12 h por 5 días'),
    (10, 12, '2026-10-01 09:00:00', 'Paciente acude por: revisión de glucosa', 'Metformina 850 mg con la comida'),
    (11, 13, '2026-10-08 09:00:00', 'Paciente acude por: seguimiento de hipertensión', 'Continuar losartán; registro de presión en casa'),
    (12, 15, '2026-10-22 09:00:00', 'Paciente acude por: resultados de laboratorio', 'Ajuste de dieta; control en 3 meses'),
    (13, 16, '2026-10-05 10:00:00', 'Paciente acude por: diarrea desde hace dos días', 'Suero oral y dieta blanda'),
    (14, 17, '2026-10-06 11:00:00', 'Paciente acude por: fiebre y dolor de garganta', 'Amoxicilina 500 mg cada 8 h por 7 días'),
    (15, 18, '2026-10-07 12:00:00', 'Paciente acude por: torcedura de tobillo jugando fútbol', 'Vendaje, reposo y hielo; ibuprofeno 400 mg'),
    (16, 19, '2026-10-09 13:00:00', 'Paciente acude por: palpitaciones', 'Holter de 24 h; anticoagulación en valoración'),
    (17, 20, '2026-10-13 10:00:00', 'Paciente acude por: ardor al orinar', 'Nitrofurantoína 100 mg cada 12 h por 5 días'),
    (18, 21, '2026-10-14 08:30:00', 'Paciente acude por: dolor de cabeza frecuente', 'Paracetamol según dolor; diario de cefaleas'),
    (19, 23, '2026-10-20 10:00:00', 'Paciente acude por: ardor en el estómago', 'Omeprazol 20 mg en ayunas por 4 semanas'),
    (20, 24, '2026-10-21 10:30:00', 'Paciente acude por: tos persistente', 'Nebulizaciones con solución salina'),
    (21, 25, '2026-10-27 10:00:00', 'Paciente acude por: segundo control prenatal', 'Ultrasonido normal; continuar ácido fólico'),
    (22, 27, '2026-11-03 09:00:00', 'Paciente acude por: malestar general y congestión', 'Reposo, líquidos y paracetamol'),
    (23, 28, '2026-11-10 09:00:00', 'Paciente acude por: dolor abdominal', 'Omeprazol 20 mg por 2 semanas'),
    (24, 29, '2026-11-17 16:00:00', 'Paciente acude por: revisión de piel', 'Crema con hidrocortisona al 1 % por 7 días'),
    (25, 30, '2026-11-24 09:00:00', 'Paciente acude por: seguimiento', 'Alta; sin tratamiento'),
    (26, 31, '2026-11-04 12:00:00', 'Paciente acude por: resultados de prueba de esfuerzo', 'Amlodipino 5 mg cada 24 h'),
    (27, 32, '2026-11-04 12:45:00', 'Paciente acude por: chequeo general', 'Control de presión mensual'),
    (28, 34, '2026-11-06 08:00:00', 'Paciente acude por: infección de garganta', 'Ibuprofeno 400 mg cada 8 h por 3 días'),
    (29, 35, '2026-11-11 09:00:00', 'Paciente acude por: resfriado', 'Lavados nasales y paracetamol infantil'),
    (30, 36, '2026-11-12 10:00:00', 'Paciente acude por: dolor de cabeza y presión alta', 'Toma de presión diaria; cita con cardiología'),
    (31, 37, '2026-11-13 12:00:00', 'Paciente acude por: revisión de tobillo', 'Rehabilitación por 2 semanas'),
    (32, 38, '2026-11-18 16:00:00', 'Paciente acude por: acné en espalda', 'Gel de adapaleno por la noche'),
    (33, 40, '2026-11-20 10:00:00', 'Paciente acude por: dolor de estómago y diarrea', 'Suero oral; probióticos por 5 días'),
    (34, 41, '2026-11-25 13:00:00', 'Paciente acude por: dolor de espalda baja', 'Fisioterapia y naproxeno 250 mg'),
    (35, 43, '2026-12-01 09:00:00', 'Paciente acude por: fiebre y tos', 'Paracetamol y abundantes líquidos'),
    (36, 44, '2026-12-03 09:00:00', 'Paciente acude por: control de presión', 'Continuar tratamiento'),
    (37, 46, '2026-12-07 10:00:00', 'Paciente acude por: tercer control prenatal (reagendado)', 'Evolución normal');

-- ------------------------------------------------------------
-- 8. consulta_diagnostico (N:M Consulta - Diagnóstico)
-- ------------------------------------------------------------
INSERT INTO consulta_diagnostico (id_consulta, id_diagnostico) VALUES
    (1, 3),  -- I10
    (2, 1),  -- J06.9
    (3, 11),  -- L70.0
    (4, 12),  -- L20.9
    (5, 17),  -- Z00.0
    (6, 2),  -- J00
    (7, 9),  -- R07.4
    (7, 3),  -- I10
    (8, 14),  -- Z34.9
    (9, 15),  -- M54.5
    (10, 4),  -- E11.9
    (10, 5),  -- E66.9
    (11, 3),  -- I10
    (12, 4),  -- E11.9
    (13, 7),  -- A09
    (14, 1),  -- J06.9
    (15, 16),  -- S93.4
    (16, 10),  -- I48
    (16, 3),  -- I10
    (17, 13),  -- N39.0
    (18, 8),  -- R51
    (19, 6),  -- K29.7
    (20, 1),  -- J06.9
    (21, 14),  -- Z34.9
    (22, 1),  -- J06.9
    (22, 8),  -- R51
    (23, 6),  -- K29.7
    (24, 12),  -- L20.9
    (25, 17),  -- Z00.0
    (26, 3),  -- I10
    (27, 17),  -- Z00.0
    (27, 3),  -- I10
    (28, 1),  -- J06.9
    (29, 2),  -- J00
    (30, 8),  -- R51
    (30, 3),  -- I10
    (31, 16),  -- S93.4
    (32, 11),  -- L70.0
    (33, 7),  -- A09
    (34, 15),  -- M54.5
    (35, 1),  -- J06.9
    (36, 3),  -- I10
    (37, 14);  -- Z34.9

COMMIT;

-- Conteo rápido para comprobar la carga
SELECT 'especialidad' AS tabla, COUNT(*) AS filas FROM especialidad
UNION ALL SELECT 'diagnostico', COUNT(*) FROM diagnostico
UNION ALL SELECT 'medico', COUNT(*) FROM medico
UNION ALL SELECT 'medico_especialidad', COUNT(*) FROM medico_especialidad
UNION ALL SELECT 'paciente', COUNT(*) FROM paciente
UNION ALL SELECT 'cita', COUNT(*) FROM cita
UNION ALL SELECT 'consulta', COUNT(*) FROM consulta
UNION ALL SELECT 'consulta_diagnostico', COUNT(*) FROM consulta_diagnostico;
