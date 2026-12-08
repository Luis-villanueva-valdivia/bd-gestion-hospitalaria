# Documento de análisis · Sistema de gestión hospitalaria y citas médicas

**Issue:** ISS-04 · **Milestone:** 2. Diseño · **Equipo 1**

**Fuentes:**
- Enunciado del escenario del Equipo 1 (documento *Proyecto Integrador · Diseño de Bases de Datos Relacionales*)
- Decisiones de diseño acordadas el 4 de diciembre de 2026 (ISS-02): [`README.md`](../../README.md)
- Diagrama ER y sus reglas (ISS-05): [`docs/02_diagrama_ER/relaciones_y_reglas.md`](../02_diagrama_ER/relaciones_y_reglas.md)

---

## 1. Descripción del problema

El hospital guarda la información de pacientes, médicos, especialidades, citas y consultas en lugares distintos. Por eso no controla bien la agenda de cada médico y pierde el historial de atención de los pacientes.

El sistema es una base de datos relacional en MySQL 8 que centraliza esa información. Con ella el hospital puede:

- Registrar pacientes y médicos, y adscribir a cada médico a una o varias especialidades.
- Programar, reprogramar y cancelar citas sin que un médico tenga dos citas a la misma hora.
- Documentar las consultas que sí se atendieron, con sus diagnósticos.
- Consultar agendas, historial clínico básico e indicadores de atención.

## 2. Actores y funciones

| Actor | Funciones en el sistema |
|---|---|
| **Recepcionista** | Registra y actualiza pacientes. Programa, reprograma y cancela citas. Consulta la agenda de los médicos y las citas de un paciente. |
| **Médico** | Consulta su agenda. Registra la consulta de una cita atendida y le asigna diagnósticos. Consulta el historial clínico básico de sus pacientes. |
| **Administrador** | Registra, actualiza y desactiva médicos y pacientes. Administra los catálogos de especialidades y diagnósticos, y las adscripciones de médicos. Consulta los reportes e indicadores. |

El paciente no usa el sistema directamente. Sus datos los captura el recepcionista.

## 3. Requerimientos funcionales

| ID | Requerimiento | Grupo del enunciado |
|---|---|---|
| RF-01 | El sistema debe permitir registrar, actualizar y desactivar pacientes. | 1 |
| RF-02 | El sistema debe permitir registrar, actualizar y desactivar médicos. | 1 |
| RF-03 | El sistema debe permitir consultar pacientes ordenados por apellido y médicos filtrados por especialidad. | 1 |
| RF-04 | El sistema debe permitir administrar el catálogo de especialidades y la adscripción de médicos a especialidades. | 2 |
| RF-05 | El sistema debe permitir programar una cita con paciente, médico, especialidad, fecha y hora de inicio y fin, y motivo. | 3 |
| RF-06 | El sistema debe permitir reprogramar una cita. | 3 |
| RF-07 | El sistema debe permitir cancelar una cita. | 3 |
| RF-08 | El sistema debe permitir registrar la consulta de una cita atendida y asignarle diagnósticos del catálogo. | 4 |
| RF-09 | El sistema debe permitir consultar la agenda de un médico, las citas de un paciente en un rango de fechas y su historial clínico básico. | 5 |
| RF-10 | El sistema debe generar indicadores de citas por especialidad, estado, médico y mes, y de diagnósticos más frecuentes. | 5 |

## 4. Reglas de negocio

### Reglas del enunciado

| ID | Regla |
|---|---|
| RN-01 | Cada cita se asigna a un paciente y a un médico. |
| RN-02 | Un médico puede estar adscrito a varias especialidades y una especialidad puede contar con varios médicos. |
| RN-03 | Una cita cancelada no se considera atendida. |
| RN-04 | Una cita puede generar como máximo un registro de consulta; una consulta puede contener varios diagnósticos. |
| RN-05 | El horario de un médico no debe admitir citas traslapadas, según la regla temporal que defina el equipo. La regla temporal se define en RN-09. |

### Reglas de las decisiones de diseño (ISS-02)

| ID | Regla |
|---|---|
| RN-06 | Cada cita registra una especialidad, y esa especialidad debe estar adscrita al médico de la cita. |
| RN-07 | Una cita solo puede estar en uno de tres estados: `programada`, `atendida` o `cancelada`. Al crearse queda en `programada`. |
| RN-08 | La fecha y hora de fin de una cita debe ser posterior a la de inicio. |
| RN-09 | Dos citas del mismo médico se traslapan cuando `inicio_A < fin_B` e `inicio_B < fin_A`. No se permite el traslape. Las citas canceladas no cuentan. Una cita que termina justo cuando empieza otra no es traslape. La validación aplica al programar y al reprogramar. |
| RN-10 | Reprogramar una cita cambia su inicio y fin en el mismo registro. Solo se permite si la cita está `programada`. |
| RN-11 | Pacientes y médicos no se eliminan: se desactivan. No se puede borrar un registro que tenga historial asociado. |

## 5. Alcance

### Incluye

- Registro, actualización, consulta y desactivación de pacientes y médicos.
- Catálogos de especialidades y diagnósticos.
- Adscripción de médicos a especialidades.
- Programación, reprogramación y cancelación de citas, con control de traslape por médico.
- Registro de consultas y sus diagnósticos.
- Consultas de agenda, historial clínico básico e indicadores (las 10 consultas obligatorias).

### No incluye

- Interfaz gráfica ni aplicación: el sistema es solo la base de datos y sus scripts SQL.
- Usuarios, contraseñas ni control de acceso por actor.
- Horarios laborales o turnos de los médicos: solo se valida que sus citas no se traslapen.
- Expediente clínico completo: estudios, recetas detalladas, signos vitales.
- Hospitalización, camas, farmacia, inventario y facturación.
- Recordatorios o notificaciones a pacientes.
