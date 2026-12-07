# ISS-05 — Relaciones y reglas de negocio del diagrama ER

## Entidades y atributos relevantes

| Entidad | Atributos representados |
|---|---|
| `paciente` | `id_paciente` (PK), nombres, apellido_paterno, apellido_materno, fecha_nacimiento, telefono, correo, direccion, activo |
| `medico` | `id_medico` (PK), nombres, apellido_paterno, apellido_materno, cedula_profesional (UNIQUE), telefono, correo, activo |
| `especialidad` | `id_especialidad` (PK), nombre (UNIQUE), descripcion |
| `medico_especialidad` | `id_medico` (PK/FK), `id_especialidad` (PK/FK); PK compuesta |
| `cita` | `id_cita` (PK), `id_paciente` (FK), `id_medico` (FK), `id_especialidad` (FK), fecha_hora_inicio, fecha_hora_fin, motivo, estado |
| `consulta` | `id_consulta` (PK), `id_cita` (FK/UNIQUE), fecha_hora_consulta, notas, tratamiento |
| `diagnostico` | `id_diagnostico` (PK), codigo (UNIQUE), nombre, descripcion |
| `consulta_diagnostico` | `id_consulta` (PK/FK), `id_diagnostico` (PK/FK); PK compuesta |

> Los atributos son la propuesta conceptual para ISS-05. Los tipos, nulabilidad y restricciones definitivas se validan en ISS-06 con Luis y deben quedar sincronizados con el DDL de ISS-08.

## Relaciones y reglas de negocio

1. **Paciente — Cita (1:N).** Un paciente puede registrar cero o muchas citas; cada cita corresponde a exactamente un paciente. Se implementa con `cita.id_paciente`.
2. **Médico — Cita (1:N).** Un médico puede tener cero o muchas citas; cada cita se asigna a exactamente un médico. Se implementa con `cita.id_medico`.
3. **Especialidad — Cita (1:N).** Una especialidad puede aparecer en cero o muchas citas; cada cita registra exactamente una especialidad en `cita.id_especialidad`.
4. **Médico — Especialidad (N:M).** Un médico puede estar adscrito a varias especialidades y una especialidad puede contar con varios médicos. Se resuelve con `medico_especialidad`, cuya PK compuesta es (`id_medico`, `id_especialidad`). En el diagrama se muestra mediante dos relaciones 1:N hacia la entidad asociativa.
5. **Cita — Consulta (1:0..1).** Una cita puede no tener consulta o tener como máximo una. Cada consulta pertenece obligatoriamente a una cita. `consulta.id_cita` es FK NOT NULL y UNIQUE. Una cita programada o cancelada puede no haber generado consulta.
6. **Consulta — Diagnóstico (N:M).** Una consulta puede asociarse con varios diagnósticos y un diagnóstico puede aparecer en distintas consultas. Se resuelve con `consulta_diagnostico`, cuya PK compuesta es (`id_consulta`, `id_diagnostico`).

## Restricción adicional acordada en ISS-02

`cita` conserva las FK simples a `medico` y `especialidad` y añade la FK compuesta (`id_medico`, `id_especialidad`) → `medico_especialidad`. Así se garantiza que la especialidad seleccionada para la cita esté adscrita al médico. Es una restricción adicional de integridad, no una séptima relación conceptual.

## Reglas temporales y de conservación

- `fecha_hora_fin` debe ser posterior a `fecha_hora_inicio` (`CHECK`).
- Dos citas del mismo médico se traslapan cuando `inicio_A < fin_B` e `inicio_B < fin_A`; las citas `cancelada` no cuentan. Se controla mediante triggers `BEFORE INSERT` y `BEFORE UPDATE` en `cita`.
- La reprogramación actualiza inicio y fin en la misma fila y solo se permite cuando la cita está `programada`.
- Paciente y médico no se eliminan físicamente: se desactivan mediante `activo = FALSE`. Las FK usan `ON DELETE RESTRICT` para conservar el historial.
- Estados permitidos de cita: `programada`, `atendida`, `cancelada`.

## Comprobación de criterios de ISS-05

- 8 entidades (mínimo 6).
- 6 relaciones conceptuales (mínimo 6).
- 3 relaciones 1:N: Paciente–Cita, Médico–Cita y Especialidad–Cita.
- 2 relaciones N:M: Médico–Especialidad y Consulta–Diagnóstico, ambas resueltas mediante tablas asociativas.
- Cardinalidad opcional Cita–Consulta (1:0..1) y opcionalidad de entidades que pueden existir sin asociaciones explicadas arriba.
