# Enunciado del escenario · Equipo 1

**Sistema de gestión hospitalaria y citas médicas**

Transcripción de la sección del Equipo 1 del documento *Proyecto Integrador · Diseño de Bases de Datos Relacionales*, más las partes generales que aplican a todos los equipos.

---

## Contexto

Un hospital necesita centralizar la información de pacientes, médicos, especialidades, citas y consultas para controlar la agenda y conservar el historial de atención.

## Descripción formal

Diseñar una base de datos relacional para registrar pacientes, administrar la adscripción de médicos a especialidades, programar citas y documentar las consultas efectivamente atendidas.

## Requerimientos funcionales (agrupados, como vienen en el enunciado)

1. Registrar, actualizar y consultar pacientes y médicos.
2. Administrar el catálogo de especialidades y la adscripción de médicos.
3. Programar, reprogramar y cancelar citas.
4. Registrar la atención de una cita y sus diagnósticos.
5. Consultar agendas e historial clínico básico.

> La lista de verificación pide **al menos 10 requerimientos funcionales**, por eso hay que desglosar estos 5.

## Requerimientos de datos y entidades sugeridas

Paciente, Médico, Especialidad, Médico_Especialidad, Cita, Consulta, Diagnóstico, Consulta_Diagnóstico.

El equipo debe definir atributos, dominios, claves, estados, fechas y datos históricos pertinentes; esta lista no es el modelo final.

## Reglas de negocio originales

| ID | Regla |
|---|---|
| RN-01 | Cada cita se asigna a un paciente y a un médico. |
| RN-02 | Un médico puede estar adscrito a varias especialidades y una especialidad puede contar con varios médicos. |
| RN-03 | Una cita cancelada no se considera atendida. |
| RN-04 | Una cita puede generar como máximo un registro de consulta; una consulta puede contener varios diagnósticos. |
| RN-05 | El horario de un médico no debe admitir citas traslapadas, según la regla temporal que defina el equipo. |

## Relaciones y cardinalidades mínimas sugeridas

- Paciente 1:N Cita
- Médico 1:N Cita
- Médico N:M Especialidad (Médico_Especialidad)
- Cita 1:0..1 Consulta
- Consulta N:M Diagnóstico (Consulta_Diagnóstico)

Además, el modelo final debe cumplir el mínimo común de 3 relaciones 1:N y 2 relaciones N:M, y tener al menos 6 relaciones en total. Si una cardinalidad sugerida requiere precisión temporal o participación opcional, el equipo debe explicitarla.

## Consultas SQL obligatorias (progresión)

1. Listar pacientes ordenados por apellido.
2. Mostrar médicos filtrados por especialidad.
3. Consultar las citas de un paciente para un rango de fechas.
4. Mostrar agenda de un médico para una fecha.
5. Contar citas por especialidad y estado.
6. Encontrar pacientes con más de tres citas en un periodo (HAVING).
7. Identificar médicos sin citas en un periodo (LEFT JOIN).
8. Obtener los diagnósticos más frecuentes.
9. Comparar citas atendidas, canceladas y pendientes por médico.
10. Generar un reporte mensual de citas por especialidad con JOIN y agregación.

## Criterios de demostración

Registrar paciente y médico; programar una cita; cancelarla o marcarla atendida; documentar consulta y diagnósticos; demostrar consultas de agenda e indicadores.

La demostración debe usar datos ficticios, mostrar integridad de las relaciones y ejecutar al menos una consulta de cada nivel de dificultad.

---

## Entregable 1 · Reporte técnico (general)

1. Documento de análisis: problema, actores, requerimientos funcionales y reglas de negocio.
2. Diagrama Entidad-Relación con entidades, atributos relevantes, relaciones y cardinalidades.
3. Modelo relacional con tablas, atributos, PK, FK y restricciones.
4. Documento de normalización hasta 3FN con justificaciones.
5. Script DDL completo para crear la base de datos y sus objetos.
6. Script DML para cargar datos de prueba coherentes.
7. Archivo con las 10 consultas SQL obligatorias y comentarios.
8. Documento de índices y optimización, incluyendo evidencia de EXPLAIN.
9. Evidencias de ejecución y demostración funcional.
10. Presentación final y defensa individual.

## Entregable 2 · Presentación

Presentación del problema · Modelo ER · Modelo relacional y normalización · Demostración en MySQL · Consultas y optimización · Preguntas.

## Lista de verificación docente

- [ ] El análisis presenta el problema, actores, al menos 10 requerimientos funcionales y reglas claras.
- [ ] El modelo contiene al menos 6 entidades principales y 6 relaciones.
- [ ] Se observan al menos 3 relaciones 1:N y 2 relaciones N:M correctamente resueltas.
- [ ] Todas las tablas tienen PK y las relaciones tienen FK apropiadas.
- [ ] Se justificó la normalización hasta 3FN.
- [ ] Las restricciones corresponden a reglas de negocio y dominios.
- [ ] Los datos de prueba son coherentes y suficientes para demostrar consultas.
- [ ] Las 10 consultas obligatorias se ejecutan y corresponden a niveles graduales.
- [ ] Se implementaron al menos 3 índices adicionales justificados.
- [ ] Se documentó EXPLAIN y un análisis de plan de consulta.
- [ ] La demostración funciona y cada integrante puede explicar decisiones de diseño.

## Consideraciones finales

No se aceptan relaciones N:M sin tabla asociativa, consultas que no se ejecuten sobre la base implementada ni documentación que contradiga el diseño físico. Los integrantes deben conocer el modelo conceptual, el modelo lógico, las restricciones y la implementación SQL.
