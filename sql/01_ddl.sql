-- ============================================================
-- Proyecto: Sistema de gestión hospitalaria y citas médicas
-- Archivo:  01_ddl.sql
-- Contenido: creación de la base, tablas, restricciones y trigger
-- Ejecutar después de: (ninguno)
-- ============================================================
-- Implementa exactamente docs/03_modelo_relacional/modelo_relacional.md.
-- Las tablas se crean en el orden que exigen las llaves foráneas:
--   1. paciente, medico, especialidad, diagnostico (no dependen de nadie)
--   2. medico_especialidad (depende de medico y especialidad)
--   3. cita                (depende de paciente, medico, especialidad
--                           y medico_especialidad)
--   4. consulta            (depende de cita)
--   5. consulta_diagnostico (depende de consulta y diagnostico)
-- Todas las FK usan ON DELETE RESTRICT: el historial clínico no se
-- borra; pacientes y médicos se dan de baja con activo = FALSE.
-- ============================================================

-- Se borra y se vuelve a crear la base para poder correr el script
-- desde cero las veces que haga falta.
DROP DATABASE IF EXISTS gestion_hospitalaria;

CREATE DATABASE gestion_hospitalaria
    DEFAULT CHARACTER SET utf8mb4
    DEFAULT COLLATE utf8mb4_0900_ai_ci;

USE gestion_hospitalaria;


-- ------------------------------------------------------------
-- 1. paciente
-- Datos de identificación y contacto de cada paciente.
-- ------------------------------------------------------------
CREATE TABLE paciente (
    id_paciente       INT UNSIGNED  NOT NULL AUTO_INCREMENT,
    nombres           VARCHAR(80)   NOT NULL,
    apellido_paterno  VARCHAR(60)   NOT NULL,
    apellido_materno  VARCHAR(60)   NULL,
    fecha_nacimiento  DATE          NOT NULL,
    telefono          VARCHAR(15)   NULL,
    correo            VARCHAR(120)  NULL,
    direccion         VARCHAR(200)  NULL,
    -- Baja lógica: el paciente no se borra para conservar su historial.
    activo            BOOLEAN       NOT NULL DEFAULT TRUE,

    -- Cada paciente se identifica de forma única por su id.
    CONSTRAINT pk_paciente PRIMARY KEY (id_paciente),
    -- Dos pacientes no pueden compartir correo (si lo registran).
    CONSTRAINT uq_paciente_correo UNIQUE (correo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- ------------------------------------------------------------
-- 2. medico
-- Datos del personal médico.
-- ------------------------------------------------------------
CREATE TABLE medico (
    id_medico           INT UNSIGNED  NOT NULL AUTO_INCREMENT,
    nombres             VARCHAR(80)   NOT NULL,
    apellido_paterno    VARCHAR(60)   NOT NULL,
    apellido_materno    VARCHAR(60)   NULL,
    cedula_profesional  VARCHAR(20)   NOT NULL,
    telefono            VARCHAR(15)   NULL,
    correo              VARCHAR(120)  NULL,
    -- Baja lógica: el médico no se borra para conservar su historial.
    activo              BOOLEAN       NOT NULL DEFAULT TRUE,

    -- Cada médico se identifica de forma única por su id.
    CONSTRAINT pk_medico PRIMARY KEY (id_medico),
    -- La cédula profesional identifica a un solo médico.
    CONSTRAINT uq_medico_cedula UNIQUE (cedula_profesional),
    -- Dos médicos no pueden compartir correo (si lo registran).
    CONSTRAINT uq_medico_correo UNIQUE (correo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- ------------------------------------------------------------
-- 3. especialidad (catálogo)
-- ------------------------------------------------------------
CREATE TABLE especialidad (
    id_especialidad  INT UNSIGNED  NOT NULL AUTO_INCREMENT,
    nombre           VARCHAR(80)   NOT NULL,
    descripcion      VARCHAR(255)  NULL,

    -- Cada especialidad se identifica de forma única por su id.
    CONSTRAINT pk_especialidad PRIMARY KEY (id_especialidad),
    -- El catálogo no admite dos especialidades con el mismo nombre.
    CONSTRAINT uq_especialidad_nombre UNIQUE (nombre)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- ------------------------------------------------------------
-- 4. diagnostico (catálogo estilo CIE-10)
-- ------------------------------------------------------------
CREATE TABLE diagnostico (
    id_diagnostico  INT UNSIGNED  NOT NULL AUTO_INCREMENT,
    codigo          VARCHAR(10)   NOT NULL,
    nombre          VARCHAR(150)  NOT NULL,
    descripcion     VARCHAR(255)  NULL,

    -- Cada diagnóstico se identifica de forma única por su id.
    CONSTRAINT pk_diagnostico PRIMARY KEY (id_diagnostico),
    -- Un código CIE-10 corresponde a un solo diagnóstico del catálogo.
    CONSTRAINT uq_diagnostico_codigo UNIQUE (codigo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- ------------------------------------------------------------
-- 5. medico_especialidad (tabla asociativa)
-- Resuelve la relación N:M Médico — Especialidad.
-- ------------------------------------------------------------
CREATE TABLE medico_especialidad (
    id_medico        INT UNSIGNED  NOT NULL,
    id_especialidad  INT UNSIGNED  NOT NULL,

    -- PK compuesta: impide registrar dos veces la misma adscripción
    -- de un médico a una especialidad.
    CONSTRAINT pk_medico_especialidad
        PRIMARY KEY (id_medico, id_especialidad),
    -- Solo se adscriben médicos que existen; no se puede borrar un
    -- médico que tenga especialidades asignadas.
    CONSTRAINT fk_medico_especialidad_medico
        FOREIGN KEY (id_medico)
        REFERENCES medico (id_medico)
        ON DELETE RESTRICT,
    -- Solo se adscriben especialidades del catálogo; no se puede
    -- borrar una especialidad que tenga médicos adscritos.
    CONSTRAINT fk_medico_especialidad_especialidad
        FOREIGN KEY (id_especialidad)
        REFERENCES especialidad (id_especialidad)
        ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- ------------------------------------------------------------
-- 6. cita
-- Tabla central: cada cita es de un paciente, con un médico y en
-- una especialidad. Las relaciones 1:N Paciente—Cita, Médico—Cita
-- y Especialidad—Cita se implementan aquí.
-- ------------------------------------------------------------
CREATE TABLE cita (
    id_cita            INT UNSIGNED  NOT NULL AUTO_INCREMENT,
    id_paciente        INT UNSIGNED  NOT NULL,
    id_medico          INT UNSIGNED  NOT NULL,
    id_especialidad    INT UNSIGNED  NOT NULL,
    fecha_hora_inicio  DATETIME      NOT NULL,
    fecha_hora_fin     DATETIME      NOT NULL,
    motivo             VARCHAR(255)  NULL,
    -- Dominio cerrado de estados: una cita cancelada no puede estar
    -- también atendida. Toda cita nueva empieza como 'programada'.
    estado             ENUM('programada','atendida','cancelada')
                                     NOT NULL DEFAULT 'programada',

    -- Cada cita se identifica de forma única por su id.
    CONSTRAINT pk_cita PRIMARY KEY (id_cita),
    -- Cada cita se asigna a un paciente existente (NOT NULL + FK).
    CONSTRAINT fk_cita_paciente
        FOREIGN KEY (id_paciente)
        REFERENCES paciente (id_paciente)
        ON DELETE RESTRICT,
    -- Cada cita se asigna a un médico existente (NOT NULL + FK).
    CONSTRAINT fk_cita_medico
        FOREIGN KEY (id_medico)
        REFERENCES medico (id_medico)
        ON DELETE RESTRICT,
    -- Cada cita registra una especialidad del catálogo (NOT NULL + FK).
    CONSTRAINT fk_cita_especialidad
        FOREIGN KEY (id_especialidad)
        REFERENCES especialidad (id_especialidad)
        ON DELETE RESTRICT,
    -- El médico de la cita debe tener adscrita la especialidad de la
    -- cita: la pareja (médico, especialidad) tiene que existir en
    -- medico_especialidad.
    CONSTRAINT fk_cita_medico_especialidad
        FOREIGN KEY (id_medico, id_especialidad)
        REFERENCES medico_especialidad (id_medico, id_especialidad)
        ON DELETE RESTRICT,
    -- La hora de fin debe ser posterior a la de inicio.
    CONSTRAINT chk_cita_fechas
        CHECK (fecha_hora_fin > fecha_hora_inicio)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- ------------------------------------------------------------
-- 7. consulta
-- Atención que se registra a partir de una cita.
-- Relación Cita 1:0..1 Consulta.
-- ------------------------------------------------------------
CREATE TABLE consulta (
    id_consulta          INT UNSIGNED  NOT NULL AUTO_INCREMENT,
    id_cita              INT UNSIGNED  NOT NULL,
    fecha_hora_consulta  DATETIME      NOT NULL,
    notas                TEXT          NULL,
    tratamiento          TEXT          NULL,

    -- Cada consulta se identifica de forma única por su id.
    CONSTRAINT pk_consulta PRIMARY KEY (id_consulta),
    -- Una cita genera como máximo una consulta.
    CONSTRAINT uq_consulta_cita UNIQUE (id_cita),
    -- No existe consulta sin su cita (NOT NULL + FK); no se puede
    -- borrar una cita que ya tenga consulta.
    CONSTRAINT fk_consulta_cita
        FOREIGN KEY (id_cita)
        REFERENCES cita (id_cita)
        ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- ------------------------------------------------------------
-- 8. consulta_diagnostico (tabla asociativa)
-- Resuelve la relación N:M Consulta — Diagnóstico.
-- ------------------------------------------------------------
CREATE TABLE consulta_diagnostico (
    id_consulta     INT UNSIGNED  NOT NULL,
    id_diagnostico  INT UNSIGNED  NOT NULL,

    -- PK compuesta: una consulta no repite el mismo diagnóstico.
    CONSTRAINT pk_consulta_diagnostico
        PRIMARY KEY (id_consulta, id_diagnostico),
    -- Solo se diagnostican consultas que existen; no se puede borrar
    -- una consulta que tenga diagnósticos.
    CONSTRAINT fk_consulta_diagnostico_consulta
        FOREIGN KEY (id_consulta)
        REFERENCES consulta (id_consulta)
        ON DELETE RESTRICT,
    -- Solo se usan diagnósticos del catálogo; no se puede borrar un
    -- diagnóstico que ya se usó en alguna consulta.
    CONSTRAINT fk_consulta_diagnostico_diagnostico
        FOREIGN KEY (id_diagnostico)
        REFERENCES diagnostico (id_diagnostico)
        ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- ============================================================
-- 9. Triggers anti-traslape de citas
-- ------------------------------------------------------------
-- Regla de negocio: el horario de un médico no admite citas
-- traslapadas. Un CHECK solo puede ver la fila que se inserta, no
-- las demás citas, por eso la regla se valida con triggers.
--
-- Dos citas A y B del MISMO médico se traslapan si:
--     A.inicio < B.fin  AND  B.inicio < A.fin
-- * Las citas 'cancelada' no cuentan: cancelar libera el horario.
-- * Una cita que termina justo cuando empieza otra (10:30 y 10:30)
--   NO es traslape, porque se usa < y no <=.
-- * Si la cita nueva ya viene 'cancelada' no ocupa horario, así que
--   no se valida.
-- Si hay traslape se cancela la operación con SIGNAL SQLSTATE '45000'
-- (error definido por el usuario) y la cita no se guarda.
-- ============================================================

DELIMITER //

-- ------------------------------------------------------------
-- trg_cita_before_insert
-- Valida el traslape al programar una cita nueva.
-- ------------------------------------------------------------
CREATE TRIGGER trg_cita_before_insert
BEFORE INSERT ON cita
FOR EACH ROW
BEGIN
    IF NEW.estado <> 'cancelada' AND EXISTS (
        SELECT 1
        FROM cita c
        WHERE c.id_medico = NEW.id_medico
          AND c.estado <> 'cancelada'
          AND NEW.fecha_hora_inicio < c.fecha_hora_fin
          AND c.fecha_hora_inicio < NEW.fecha_hora_fin
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El médico ya tiene una cita en ese horario';
    END IF;
END//

-- ------------------------------------------------------------
-- trg_cita_before_update
-- Valida al reprogramar (cambiar fechas), al cambiar de médico o al
-- reactivar una cita cancelada.
-- 1. Solo se reprograma una cita 'programada': una atendida o
--    cancelada ya no cambia de horario (decisión de diseño).
-- 2. La cita no se compara consigo misma (c.id_cita <> NEW.id_cita);
--    si no, al moverla 15 minutos chocaría con su propio horario.
-- ------------------------------------------------------------
CREATE TRIGGER trg_cita_before_update
BEFORE UPDATE ON cita
FOR EACH ROW
BEGIN
    IF OLD.estado <> 'programada'
       AND (NEW.fecha_hora_inicio <> OLD.fecha_hora_inicio
            OR NEW.fecha_hora_fin <> OLD.fecha_hora_fin) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Solo se puede reprogramar una cita programada';
    END IF;

    IF NEW.estado <> 'cancelada' AND EXISTS (
        SELECT 1
        FROM cita c
        WHERE c.id_medico = NEW.id_medico
          AND c.id_cita <> NEW.id_cita
          AND c.estado <> 'cancelada'
          AND NEW.fecha_hora_inicio < c.fecha_hora_fin
          AND c.fecha_hora_inicio < NEW.fecha_hora_fin
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El médico ya tiene una cita en ese horario';
    END IF;
END//

DELIMITER ;
