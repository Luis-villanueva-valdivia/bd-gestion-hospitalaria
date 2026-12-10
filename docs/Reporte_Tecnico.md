Equipo #1

Castillo Machado Oswaldo
Ontiveros Alcocer Jose Armando
Villanueva Valdivia Luis Adrian

Diseño de Bases de Datos

09/12/2026



# 1. Análisis


**Issue:** ISS-04 · **Milestone:** 2. Diseño · **Equipo 1**

**Fuentes:**
- Enunciado del escenario del Equipo 1 (documento *Proyecto Integrador · Diseño de Bases de Datos Relacionales*)
- Decisiones de diseño acordadas el 4 de diciembre de 2026 (ISS-02): [`README.md`](../README.md)
- Diagrama ER y sus reglas (ISS-05): [`docs/02_diagrama_ER/relaciones_y_reglas.md`](02_diagrama_ER/relaciones_y_reglas.md)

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


# 2. Diagrama entidad-relación

![Diagrama ER](02_diagrama_ER/diagrama_er.png)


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


# 3. Modelo relacional


**Proyecto:** Sistema de gestión hospitalaria y citas médicas  
**Responsable:** Oswaldo (con Luis)  
**Base de diseño:** diagrama ER de ISS-05 y decisiones de diseño de ISS-02  
**Motor objetivo:** MySQL 8 / InnoDB / `utf8mb4`

Este documento traduce el diagrama entidad-relación a ocho tablas relacionales. Define sus columnas, tipos de datos, nulabilidad, llaves y restricciones. El script `sql/01_ddl.sql` de ISS-08 debe implementar este modelo sin cambiar nombres, tipos ni reglas. Cualquier ajuste debe revisarse con Luis antes de modificar este documento o el DDL.

## 1. Esquema en notación relacional

Convenciones: los atributos en **negritas** son llaves primarias (PK); los atributos marcados con `*` son llaves foráneas (FK). En las tablas asociativas, los dos atributos forman una PK compuesta y también son FK.

- paciente(**id_paciente**, nombres, apellido_paterno, apellido_materno, fecha_nacimiento, telefono, correo, direccion, activo)
- medico(**id_medico**, nombres, apellido_paterno, apellido_materno, cedula_profesional, telefono, correo, activo)
- especialidad(**id_especialidad**, nombre, descripcion)
- medico_especialidad(**id_medico**, **id_especialidad**) — ambos atributos también son FK.
- cita(**id_cita**, id_paciente*, id_medico*, id_especialidad*, fecha_hora_inicio, fecha_hora_fin, motivo, estado)
- consulta(**id_consulta**, id_cita*, fecha_hora_consulta, notas, tratamiento)
- diagnostico(**id_diagnostico**, codigo, nombre, descripcion)
- consulta_diagnostico(**id_consulta**, **id_diagnostico**) — ambos atributos también son FK.

En las dos tablas asociativas, los atributos en negritas forman la PK compuesta y cada uno también es FK.

## 2. Reglas generales del modelo

- **Motor y codificación:** todas las tablas se implementan con `ENGINE=InnoDB` y `DEFAULT CHARSET=utf8mb4`.
- **Nombres:** tablas y columnas en español, `snake_case` y sin acentos.
- **PK simples:** `id_<tabla> INT UNSIGNED AUTO_INCREMENT`.
- **PK compuestas:** únicamente en `medico_especialidad` y `consulta_diagnostico`, formadas por las dos FK de cada tabla asociativa.
- **FK:** columnas `INT UNSIGNED NOT NULL`, con el mismo nombre que la PK referenciada.
- **Borrado:** todas las FK usan `ON DELETE RESTRICT`. Los pacientes y médicos no se eliminan físicamente; se desactivan mediante `activo = FALSE` para conservar el historial.
- **Valores por defecto:** `activo` inicia en `TRUE` y `cita.estado` inicia en `'programada'`.
- **Restricciones nombradas:** se utilizan los prefijos `pk_` para PK, `fk_<tabla>_<referencia>` para FK, `uq_<tabla>_<columna>` para valores únicos y `chk_<tabla>_<regla>` para condiciones.

## 3. Detalle de las tablas

En la columna **Nulo**, `No` significa `NOT NULL` y `Sí` significa que la columna permite `NULL`.

### 3.1 `paciente`

Almacena los datos de identificación y contacto de cada paciente. El campo `activo` permite darlo de baja sin eliminar su historial.

| Columna | Tipo MySQL | Nulo | Restricción / descripción |
|---|---|---:|---|
| `id_paciente` | `INT UNSIGNED AUTO_INCREMENT` | No | PK `pk_paciente` |
| `nombres` | `VARCHAR(80)` | No | Nombres del paciente |
| `apellido_paterno` | `VARCHAR(60)` | No | Apellido paterno |
| `apellido_materno` | `VARCHAR(60)` | Sí | Apellido materno opcional |
| `fecha_nacimiento` | `DATE` | No | Fecha de nacimiento |
| `telefono` | `VARCHAR(15)` | Sí | Teléfono opcional |
| `correo` | `VARCHAR(120)` | Sí | `UNIQUE` `uq_paciente_correo` |
| `direccion` | `VARCHAR(200)` | Sí | Dirección opcional |
| `activo` | `BOOLEAN` | No | `DEFAULT TRUE`; baja lógica |

### 3.2 `medico`

Almacena los datos del personal médico. La cédula profesional identifica de forma única al médico y `activo` permite desactivarlo sin borrar su historial.

| Columna | Tipo MySQL | Nulo | Restricción / descripción |
|---|---|---:|---|
| `id_medico` | `INT UNSIGNED AUTO_INCREMENT` | No | PK `pk_medico` |
| `nombres` | `VARCHAR(80)` | No | Nombres del médico |
| `apellido_paterno` | `VARCHAR(60)` | No | Apellido paterno |
| `apellido_materno` | `VARCHAR(60)` | Sí | Apellido materno opcional |
| `cedula_profesional` | `VARCHAR(20)` | No | `UNIQUE` `uq_medico_cedula` |
| `telefono` | `VARCHAR(15)` | Sí | Teléfono opcional |
| `correo` | `VARCHAR(120)` | Sí | `UNIQUE` `uq_medico_correo` |
| `activo` | `BOOLEAN` | No | `DEFAULT TRUE`; baja lógica |

### 3.3 `especialidad`

Catálogo de especialidades médicas. El nombre no se puede repetir.

| Columna | Tipo MySQL | Nulo | Restricción / descripción |
|---|---|---:|---|
| `id_especialidad` | `INT UNSIGNED AUTO_INCREMENT` | No | PK `pk_especialidad` |
| `nombre` | `VARCHAR(80)` | No | `UNIQUE` `uq_especialidad_nombre` |
| `descripcion` | `VARCHAR(255)` | Sí | Descripción opcional |

### 3.4 `medico_especialidad` (tabla asociativa)

Resuelve la relación N:M entre médicos y especialidades. La PK compuesta impide registrar dos veces la misma asociación.

| Columna | Tipo MySQL | Nulo | Restricción / descripción |
|---|---|---:|---|
| `id_medico` | `INT UNSIGNED` | No | Parte de PK `pk_medico_especialidad`; FK `fk_medico_especialidad_medico` → `medico.id_medico` |
| `id_especialidad` | `INT UNSIGNED` | No | Parte de PK `pk_medico_especialidad`; FK `fk_medico_especialidad_especialidad` → `especialidad.id_especialidad` |

**Llave primaria:** `pk_medico_especialidad` (`id_medico`, `id_especialidad`).  
**Borrado:** ambas FK usan `ON DELETE RESTRICT`.

### 3.5 `cita`

Es la tabla central del sistema. Cada cita corresponde obligatoriamente a un paciente, un médico y una especialidad.

| Columna | Tipo MySQL | Nulo | Restricción / descripción |
|---|---|---:|---|
| `id_cita` | `INT UNSIGNED AUTO_INCREMENT` | No | PK `pk_cita` |
| `id_paciente` | `INT UNSIGNED` | No | FK `fk_cita_paciente` → `paciente.id_paciente` |
| `id_medico` | `INT UNSIGNED` | No | FK `fk_cita_medico` → `medico.id_medico` |
| `id_especialidad` | `INT UNSIGNED` | No | FK `fk_cita_especialidad` → `especialidad.id_especialidad` |
| `fecha_hora_inicio` | `DATETIME` | No | Inicio de la cita |
| `fecha_hora_fin` | `DATETIME` | No | Fin de la cita |
| `motivo` | `VARCHAR(255)` | Sí | Motivo opcional |
| `estado` | `ENUM('programada','atendida','cancelada')` | No | `DEFAULT 'programada'` |

**Restricciones de tabla:**

- `fk_cita_medico_especialidad`: FK compuesta (`id_medico`, `id_especialidad`) → `medico_especialidad` (`id_medico`, `id_especialidad`). Garantiza que el médico tenga adscrita la especialidad seleccionada para la cita.
- `chk_cita_fechas`: `CHECK (fecha_hora_fin > fecha_hora_inicio)`. La hora de fin debe ser posterior a la hora de inicio.
- Todas las FK de esta tabla usan `ON DELETE RESTRICT`.
- La regla que impide traslapes entre citas del mismo médico se implementará mediante triggers `BEFORE INSERT` y `BEFORE UPDATE` en ISS-09; no es una restricción declarativa de este modelo.

La FK compuesta es una restricción adicional de integridad. No representa una séptima relación conceptual; las tres relaciones 1:N de `cita` siguen siendo Paciente–Cita, Médico–Cita y Especialidad–Cita.

### 3.6 `consulta`

Registra la atención que se realiza a partir de una cita. Cada consulta debe pertenecer a una cita y una cita puede generar como máximo una consulta.

| Columna | Tipo MySQL | Nulo | Restricción / descripción |
|---|---|---:|---|
| `id_consulta` | `INT UNSIGNED AUTO_INCREMENT` | No | PK `pk_consulta` |
| `id_cita` | `INT UNSIGNED` | No | FK `fk_consulta_cita` → `cita.id_cita`; `UNIQUE` `uq_consulta_cita` |
| `fecha_hora_consulta` | `DATETIME` | No | Fecha y hora de la consulta |
| `notas` | `TEXT` | Sí | Notas opcionales |
| `tratamiento` | `TEXT` | Sí | Tratamiento opcional |

**Borrado:** `fk_consulta_cita` usa `ON DELETE RESTRICT`.  
`NOT NULL` obliga a que toda consulta tenga una cita. `UNIQUE` en `id_cita` permite como máximo una consulta por cita; una cita puede tener cero consultas.

### 3.7 `diagnostico` (catálogo)

Catálogo de diagnósticos. `codigo` utiliza un formato de referencia estilo CIE-10 y debe ser único.

| Columna | Tipo MySQL | Nulo | Restricción / descripción |
|---|---|---:|---|
| `id_diagnostico` | `INT UNSIGNED AUTO_INCREMENT` | No | PK `pk_diagnostico` |
| `codigo` | `VARCHAR(10)` | No | `UNIQUE` `uq_diagnostico_codigo` |
| `nombre` | `VARCHAR(150)` | No | Nombre del diagnóstico |
| `descripcion` | `VARCHAR(255)` | Sí | Descripción opcional |

### 3.8 `consulta_diagnostico` (tabla asociativa)

Resuelve la relación N:M entre consultas y diagnósticos. Su PK compuesta evita repetir el mismo diagnóstico dentro de una consulta.

| Columna | Tipo MySQL | Nulo | Restricción / descripción |
|---|---|---:|---|
| `id_consulta` | `INT UNSIGNED` | No | Parte de PK `pk_consulta_diagnostico`; FK `fk_consulta_diagnostico_consulta` → `consulta.id_consulta` |
| `id_diagnostico` | `INT UNSIGNED` | No | Parte de PK `pk_consulta_diagnostico`; FK `fk_consulta_diagnostico_diagnostico` → `diagnostico.id_diagnostico` |

**Llave primaria:** `pk_consulta_diagnostico` (`id_consulta`, `id_diagnostico`).  
**Borrado:** ambas FK usan `ON DELETE RESTRICT`.

## 4. Traducción de las relaciones del ER al modelo relacional

| Relación del ER | Cardinalidad | Implementación en tablas | Regla representada |
|---|---|---|---|
| Paciente — Cita | 1:N | FK `cita.id_paciente` → `paciente.id_paciente` | Cada cita pertenece a un paciente; un paciente puede registrar cero o muchas citas. |
| Médico — Cita | 1:N | FK `cita.id_medico` → `medico.id_medico` | Cada cita se asigna a un médico; un médico puede tener cero o muchas citas. |
| Especialidad — Cita | 1:N | FK `cita.id_especialidad` → `especialidad.id_especialidad` | Cada cita registra una especialidad; una especialidad puede aparecer en cero o muchas citas. |
| Médico — Especialidad | N:M | Tabla asociativa `medico_especialidad`, con PK compuesta (`id_medico`, `id_especialidad`) | Un médico puede tener varias especialidades y una especialidad puede contar con varios médicos. |
| Cita — Consulta | 1:0..1 | FK `consulta.id_cita` con `NOT NULL` y `UNIQUE` | Cada consulta pertenece a una cita; una cita puede no tener consulta o tener como máximo una. |
| Consulta — Diagnóstico | N:M | Tabla asociativa `consulta_diagnostico`, con PK compuesta (`id_consulta`, `id_diagnostico`) | Una consulta puede asociarse con varios diagnósticos y un diagnóstico puede aparecer en distintas consultas. |

Las relaciones N:M se implementan siempre mediante sus tablas asociativas. En el diagrama conceptual, cada N:M se representa por las dos relaciones 1:N que llegan a la tabla asociativa.

**Conteo del modelo:** 8 tablas, 6 relaciones conceptuales, 3 relaciones 1:N y 2 relaciones N:M.

## 5. Reglas de negocio garantizadas por el modelo

| Regla de negocio | Cómo se garantiza |
|---|---|
| Cada cita se asigna a un paciente y a un médico. | `cita.id_paciente` y `cita.id_medico` son FK `NOT NULL`. También se requiere `cita.id_especialidad`. |
| Un médico puede estar adscrito a varias especialidades y una especialidad puede contar con varios médicos. | La tabla asociativa `medico_especialidad` implementa la relación N:M. Su PK compuesta evita asociaciones duplicadas. |
| Una cita cancelada no se considera atendida. | `cita.estado` admite un único valor del dominio `ENUM('programada','atendida','cancelada')`. |
| Una cita puede generar como máximo un registro de consulta. | `consulta.id_cita` es FK `NOT NULL` y tiene la restricción `UNIQUE` `uq_consulta_cita`. |
| Una consulta puede contener varios diagnósticos y un diagnóstico puede pertenecer a varias consultas. | La tabla asociativa `consulta_diagnostico` resuelve la relación N:M. |
| El médico debe tener la especialidad de la cita. | La FK compuesta `fk_cita_medico_especialidad` referencia la pareja (`id_medico`, `id_especialidad`) en `medico_especialidad`. |
| La fecha y hora de fin debe ser posterior al inicio. | `chk_cita_fechas` verifica `fecha_hora_fin > fecha_hora_inicio`. |
| No se permiten citas traslapadas del mismo médico; las canceladas no cuentan. | Se implementará con triggers `BEFORE INSERT` y `BEFORE UPDATE` en `cita` (ISS-09). |
| La reprogramación conserva la misma cita. | Se actualizan `fecha_hora_inicio` y `fecha_hora_fin` en la misma fila, solo cuando el estado es `programada`; el trigger vuelve a validar los traslapes (ISS-09). |
| El historial de pacientes y médicos se conserva. | No se eliminan físicamente: se cambia `activo` a `FALSE`. Todas las FK usan `ON DELETE RESTRICT`. |

La cardinalidad opcional Cita–Consulta se debe a que una cita programada o cancelada puede no haber generado una consulta. La relación inversa es obligatoria: no puede existir una consulta sin su cita.

El modelo no incorpora una restricción `CHECK` para comparar `fecha_nacimiento` con la fecha actual. Tampoco controla aquí el traslape entre filas: esa regla se implementa con los triggers de ISS-09.

## 6. Orden de creación de las tablas

Este orden respeta las dependencias de las llaves foráneas y es el que debe seguir el script `sql/01_ddl.sql` de ISS-08.

1. `paciente`, `medico`, `especialidad` y `diagnostico`: no dependen de otras tablas.
2. `medico_especialidad`: depende de `medico` y `especialidad`.
3. `cita`: depende de `paciente`, `medico`, `especialidad` y `medico_especialidad`.
4. `consulta`: depende de `cita`.
5. `consulta_diagnostico`: depende de `consulta` y `diagnostico`.

## 7. Coordinación con el DDL

Este documento es la referencia para implementar las tablas en `sql/01_ddl.sql`. Antes de fusionar cambios que afecten nombres, tipos, nulabilidad, PK, FK, `UNIQUE`, `CHECK`, valores por defecto o acciones `ON DELETE`, Oswaldo y Luis deben confirmar que el modelo y el DDL siguen siendo iguales.

El trigger de no traslape corresponde a ISS-09 y se agrega al final de `sql/01_ddl.sql`; no forma parte de las restricciones declarativas descritas para las ocho tablas en este documento.


# 4. Normalización


> Issue: ISS-07 · Fuente: `docs/03_modelo_relacional/modelo_relacional.md` (ISS-06).
> Las tablas finales de este documento son exactamente las 8 tablas del modelo relacional, con los mismos nombres de tablas y columnas.

## 1. Punto de partida: tabla sin normalizar

Supongamos que el hospital lleva todo en una sola hoja, una fila por cita: `REGISTRO_ATENCION`.
Desde el inicio se incluyen los `id_` para que las dependencias funcionales sean legibles.

| id_cita | paciente | fecha_nac | tel_paciente | medico | cedula | especialidades_medico | especialidad_cita | inicio | fin | estado | notas | diagnosticos |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | Ana López Pérez | 1990-04-12 | 9991112233 | Carlos Ruiz Díaz | 7654321 | Cardiología, Medicina interna | Cardiología | 2026-12-01 09:00 | 2026-12-01 09:30 | atendida | Presión alta | I10 Hipertensión esencial; E11 Diabetes tipo 2 |
| 2 | Ana López Pérez | 1990-04-12 | 9991112233 | Carlos Ruiz Díaz | 7654321 | Cardiología, Medicina interna | Medicina interna | 2026-12-08 10:00 | 2026-12-08 10:30 | programada | | |
| 3 | Luis Gómez Can | 1985-09-30 | 9994445566 | María Pech Uc | 1234567 | Neumología | Neumología | 2026-12-02 11:00 | 2026-12-02 11:30 | atendida | Tos crónica | J45 Asma |

Columnas completas de la tabla sin normalizar:

`REGISTRO_ATENCION(id_cita, id_paciente, paciente, fecha_nacimiento, telefono_paciente, correo_paciente, direccion_paciente, activo_paciente, id_medico, medico, cedula_profesional, telefono_medico, correo_medico, activo_medico, especialidades_medico, id_especialidad, nombre_especialidad, descripcion_especialidad, fecha_hora_inicio, fecha_hora_fin, motivo, estado, id_consulta, fecha_hora_consulta, notas, tratamiento, diagnosticos)`

Problemas visibles:

- `paciente` y `medico` guardan el nombre completo en una sola celda.
- `especialidades_medico` y `diagnosticos` guardan listas dentro de una celda.
- Los datos de Ana y del Dr. Ruiz se repiten en cada cita.
- Las citas sin consulta (cita 2) dejan vacías `notas`, `tratamiento` y `diagnosticos`.

## 2. Primera forma normal (1FN)

**Regla:** cada celda tiene un solo valor atómico, no hay grupos repetidos y cada relación tiene clave primaria.

**Cambios:**

1. `paciente` y `medico` se separan en `nombres`, `apellido_paterno` y `apellido_materno`.
2. La lista `especialidades_medico` sale a su propia relación, una fila por par médico–especialidad.
3. La lista `diagnosticos` sale a su propia relación, una fila por par consulta–diagnóstico.
4. `telefono` y `direccion` se dejan como un solo valor por persona (decisión de diseño: un teléfono de contacto y una dirección en texto).

**Relaciones en 1FN:**

- `ATENCION_1FN(`**`id_cita`**`, id_paciente, nombres_paciente, apellido_paterno_paciente, apellido_materno_paciente, fecha_nacimiento, telefono_paciente, correo_paciente, direccion, activo_paciente, id_medico, nombres_medico, apellido_paterno_medico, apellido_materno_medico, cedula_profesional, telefono_medico, correo_medico, activo_medico, id_especialidad, nombre_especialidad, descripcion_especialidad, fecha_hora_inicio, fecha_hora_fin, motivo, estado, id_consulta, fecha_hora_consulta, notas, tratamiento)`
- `MEDICO_ESP_1FN(`**`id_medico, id_especialidad`**`, nombre_especialidad, descripcion_especialidad)`
- `CONSULTA_DIAG_1FN(`**`id_consulta, id_diagnostico`**`, codigo, nombre_diagnostico, descripcion_diagnostico)`

**Anomalías que evita:**

| Tipo | Antes de 1FN | Después de 1FN |
|---|---|---|
| Inserción | Agregar un diagnóstico a la cita 1 obliga a concatenar texto en la celda. Nada impide escribir un código inexistente (`E1l`), porque no se puede validar con FK un elemento dentro de una lista. | Se inserta una fila `(id_consulta, id_diagnostico)` y la FK valida que el diagnóstico exista. |
| Actualización | Corregir el nombre de un diagnóstico obliga a reescribir toda la cadena `"I10 ...; E11 ..."`, y hay que hacerlo en cada cita donde aparezca. | Se modifica una sola fila. |
| Borrado | Para quitar solo `E11` de la cita 1 hay que recortar la cadena. Si se vacía la celda para corregirla, también se pierde `I10`. Lo mismo pasa al quitar "Medicina interna" de la lista del Dr. Ruiz: se arriesga borrar "Cardiología". | Se elimina solo la fila `(id_consulta, E11)` o `(id_medico, Medicina interna)`; las demás no se tocan. |

Además, buscar qué pacientes tienen `E11` obligaba a partir texto con `LIKE '%E11%'`. En 1FN se filtra directamente por `id_diagnostico`.

## 3. Segunda forma normal (2FN)

**Regla:** estar en 1FN y que ningún atributo no clave dependa solo de una parte de una clave compuesta.

`ATENCION_1FN` tiene clave simple (`id_cita`), así que ya cumple 2FN. Las dependencias parciales están en las dos relaciones con clave compuesta:

| Relación | Dependencia parcial | Solución |
|---|---|---|
| `MEDICO_ESP_1FN` | `id_especialidad → nombre_especialidad, descripcion_especialidad` | Sale `especialidad(id_especialidad, nombre, descripcion)` y queda `medico_especialidad(id_medico, id_especialidad)`. |
| `CONSULTA_DIAG_1FN` | `id_diagnostico → codigo, nombre_diagnostico, descripcion_diagnostico` | Sale `diagnostico(id_diagnostico, codigo, nombre, descripcion)` y queda `consulta_diagnostico(id_consulta, id_diagnostico)`. |

**Anomalías que evita:**

| Tipo | Ejemplo en el proyecto |
|---|---|
| Inserción | No se podía registrar la especialidad "Pediatría" hasta tener un médico con ella, ni dar de alta un diagnóstico del catálogo hasta que alguien lo recibiera. |
| Actualización | Renombrar "Neumología" o la descripción de `J45` obligaba a cambiar todas las filas donde aparecía. Si se olvidaba una, quedaban dos nombres para lo mismo. |
| Borrado | Si se quitaba la especialidad a la Dra. Pech, que es la única en Neumología, se perdía la especialidad completa. |

## 4. Tercera forma normal (3FN)

**Regla:** estar en 2FN y que ningún atributo no clave dependa de otro atributo no clave (sin dependencias transitivas).

En `ATENCION_1FN` hay cuatro cadenas transitivas:

| Cadena transitiva | Relación que sale |
|---|---|
| `id_cita → id_paciente → nombres, apellido_paterno, apellido_materno, fecha_nacimiento, telefono, correo, direccion, activo` | `paciente` |
| `id_cita → id_medico → nombres, apellido_paterno, apellido_materno, cedula_profesional, telefono, correo, activo` | `medico` |
| `id_cita → id_especialidad → nombre, descripcion` | `especialidad` (ya creada en 2FN) |
| `id_cita → id_consulta → fecha_hora_consulta, notas, tratamiento` | `consulta` |

Lo que queda en `cita` son solo las FK y los datos propios de la cita: `cita(id_cita, id_paciente, id_medico, id_especialidad, fecha_hora_inicio, fecha_hora_fin, motivo, estado)`.

En `consulta` la FK apunta hacia `cita` (`consulta.id_cita` con `UNIQUE`), porque la cita existe primero y puede no tener consulta. Así desaparecen las celdas vacías de las citas `programada` o `cancelada`.

**Anomalías que evita:**

| Tipo | Ejemplo en el proyecto |
|---|---|
| Inserción | No se podía dar de alta a un paciente o un médico que todavía no tuviera cita. |
| Actualización | Si Ana cambia de teléfono, había que modificar todas sus citas. Si se olvidaba una, quedaban dos teléfonos para la misma persona. |
| Borrado | Al eliminar la única cita de Luis Gómez se perdían todos sus datos personales. |

## 5. Tablas finales y dependencias funcionales

Notación: **negrita** = clave primaria; *cursiva* = clave candidata (`UNIQUE` y `NOT NULL`).

> **Sobre `correo`:** en `paciente` y `medico`, `correo` tiene `UNIQUE` pero admite `NULL`. MySQL permite varias filas con `correo = NULL`, así que `correo` **no** identifica a cada fila y **no** es clave candidata. `uq_paciente_correo` y `uq_medico_correo` son restricciones de unicidad parcial: solo impiden repetir un correo que sí está registrado.

### 5.1 `paciente`

`paciente(`**`id_paciente`**`, nombres, apellido_paterno, apellido_materno, fecha_nacimiento, telefono, correo, direccion, activo)`

- `id_paciente → nombres, apellido_paterno, apellido_materno, fecha_nacimiento, telefono, correo, direccion, activo`
- `correo` no es determinante general: dos pacientes sin correo (`NULL`) no se distinguen por él. La unicidad de los correos registrados la garantiza `uq_paciente_correo`, no una dependencia funcional.

**Por qué cumple 3FN:** la única clave candidata es `id_paciente` y todos los atributos dependen solo de ella. Ningún atributo no clave determina a otro: `correo` no determina nada en general por admitir `NULL`, y `direccion` es un solo campo de texto, así que no existe una dependencia como `codigo_postal → ciudad`.

### 5.2 `medico`

`medico(`**`id_medico`**`, nombres, apellido_paterno, apellido_materno, `*`cedula_profesional`*`, telefono, correo, activo)`

- `id_medico → nombres, apellido_paterno, apellido_materno, cedula_profesional, telefono, correo, activo`
- `cedula_profesional → id_medico` (`uq_medico_cedula`, `NOT NULL`)
- `correo` no es determinante general por admitir `NULL` (ver nota arriba); su unicidad la controla `uq_medico_correo`.

**Por qué cumple 3FN:** las claves candidatas son `id_medico` y `cedula_profesional`, ambas `NOT NULL` y únicas. Son los únicos determinantes. La especialidad no está aquí porque un médico puede tener varias (N:M).

### 5.3 `especialidad`

`especialidad(`**`id_especialidad`**`, `*`nombre`*`, descripcion)`

- `id_especialidad → nombre, descripcion`
- `nombre → id_especialidad` (`uq_especialidad_nombre`)

**Por qué cumple 3FN:** solo tiene dos determinantes y ambos son claves candidatas.

### 5.4 `medico_especialidad`

`medico_especialidad(`**`id_medico, id_especialidad`**`)`

- No hay atributos no clave; la única dependencia es la trivial `id_medico, id_especialidad → id_medico, id_especialidad`.

**Por qué cumple 3FN:** una relación formada solo por su clave no puede tener dependencias parciales ni transitivas.

### 5.5 `cita`

`cita(`**`id_cita`**`, id_paciente, id_medico, id_especialidad, fecha_hora_inicio, fecha_hora_fin, motivo, estado)`

- `id_cita → id_paciente, id_medico, id_especialidad, fecha_hora_inicio, fecha_hora_fin, motivo, estado`

**Por qué cumple 3FN:**

- `id_especialidad` no depende de `id_medico`. Un médico puede tener varias especialidades, así que `id_medico ↛ id_especialidad`. Por eso la especialidad se guarda en la cita y no hay transitividad.
- La FK compuesta `fk_cita_medico_especialidad (id_medico, id_especialidad) → medico_especialidad` es una restricción de integridad que garantiza que el médico tenga esa especialidad. No es una dependencia funcional.
- `(id_medico, fecha_hora_inicio)` no es clave candidata. Una cita `cancelada` puede compartir horario con otra, y el traslape se controla con triggers (ISS-09), no con `UNIQUE`. Por eso no aparece como determinante.

### 5.6 `consulta`

`consulta(`**`id_consulta`**`, `*`id_cita`*`, fecha_hora_consulta, notas, tratamiento)`

- `id_consulta → id_cita, fecha_hora_consulta, notas, tratamiento`
- `id_cita → id_consulta` (`uq_consulta_cita`, relación 1:0..1)

**Por qué cumple 3FN:** `id_cita` determina el resto, pero es clave candidata, así que no es transitividad. `consulta` no repite `id_paciente` ni `id_medico`: ya se obtienen por `cita`. Repetirlos sí crearía la dependencia transitiva `id_consulta → id_cita → id_paciente`.

### 5.7 `diagnostico`

`diagnostico(`**`id_diagnostico`**`, `*`codigo`*`, nombre, descripcion)`

- `id_diagnostico → codigo, nombre, descripcion`
- `codigo → id_diagnostico` (`uq_diagnostico_codigo`)

**Por qué cumple 3FN:** sus dos determinantes son claves candidatas.

### 5.8 `consulta_diagnostico`

`consulta_diagnostico(`**`id_consulta, id_diagnostico`**`)`

- No hay atributos no clave; solo la dependencia trivial.

**Por qué cumple 3FN:** igual que `medico_especialidad`, toda la relación es su clave.

## 6. Conclusión

- Las 8 tablas finales (`paciente`, `medico`, `especialidad`, `medico_especialidad`, `cita`, `consulta`, `diagnostico`, `consulta_diagnostico`) coinciden con el modelo relacional de ISS-06.
- En todas, cada determinante es la clave primaria o una clave candidata `NOT NULL` y única (`cedula_profesional`, `especialidad.nombre`, `consulta.id_cita`, `diagnostico.codigo`). Por eso cumplen 3FN e incluso la forma normal de Boyce-Codd (FNBC).
- `correo` no cuenta como clave candidata en `paciente` ni en `medico` porque admite `NULL`; su `UNIQUE` es una regla de negocio, no una dependencia funcional, y no afecta el cumplimiento de 3FN ni FNBC.
- Resumen de qué resolvió cada paso:

| Paso | Qué elimina | Tablas que aparecen |
|---|---|---|
| 1FN | Celdas con listas y nombres compuestos | Relaciones separadas para especialidades del médico y diagnósticos de la consulta |
| 2FN | Dependencias parciales en claves compuestas | `especialidad`, `medico_especialidad`, `diagnostico`, `consulta_diagnostico` |
| 3FN | Dependencias transitivas a través de `id_cita` | `paciente`, `medico`, `cita`, `consulta` |

> Nota: este documento se validó contra `docs/03_modelo_relacional/modelo_relacional.md` (ISS-06) y contra `sql/01_ddl.sql` (ISS-08). Las 8 tablas, sus columnas, claves primarias, claves foráneas y restricciones `UNIQUE` coinciden en ambos.


# 5. Script DDL

El script `sql/01_ddl.sql` elimina y recrea la base de datos `gestion_hospitalaria` para ejecutarse desde cero. Crea ocho tablas en el orden de dependencias: primero `paciente`, `medico`, `especialidad` y `diagnostico`; luego `medico_especialidad`; después `cita`, `consulta` y `consulta_diagnostico`. Todas las restricciones tienen nombres explícitos con prefijos `pk_`, `fk_`, `uq_` y `chk_`. En `cita`, el estado usa ENUM y `chk_cita_fechas` valida que el fin sea posterior al inicio. Todas las llaves foráneas aplican ON DELETE RESTRICT, y las bajas usan `activo = FALSE` para conservar el historial clínico. Una llave foránea compuesta hacia `medico_especialidad` asegura la especialidad del médico, y `uq_consulta_cita` en `consulta.id_cita` limita cada cita a una consulta. Al final define `trg_cita_before_insert` y `trg_cita_before_update` para bloquear traslapes con SQLSTATE '45000'. La siguiente captura muestra el resultado de SHOW TABLES con las ocho tablas.

![01_ddl_show_tables](06_evidencias/01_ddl_show_tables.png)


# 6. Datos de prueba (DML)

El archivo `sql/02_dml.sql` inserta datos ficticios con correos bajo el dominio reservado `.example` y los disparadores activos. Carga 6 especialidades, 17 diagnósticos estilo CIE-10, 9 médicos, 11 adscripciones médico-especialidad, 18 pacientes, 59 citas, 37 consultas y 43 asociaciones consulta-diagnóstico. Las citas van de septiembre de 2026 a enero de 2027: las pasadas están atendidas o canceladas y las futuras programadas o canceladas. Incluye dos médicos con dos especialidades, dos pacientes con 4 citas en un mes, un médico sin citas, otro con citas solo en septiembre y un paciente dado de baja con su historial. Solo las citas atendidas tienen consulta y J06.9 e I10 son los diagnósticos más repetidos. Dos citas colindan a las 12:45, lo cual no es traslape según la regla del equipo. La siguiente captura muestra el conteo de filas por tabla.

![02_dml_conteo_por_tabla](06_evidencias/02_dml_conteo_por_tabla.png)


# 7. Las 10 consultas

El script `sql/03_consultas.sql` reúne diez consultas documentadas con nivel, qué resuelve, técnica y por qué. En nivel básico incluye el directorio de pacientes por apellido (`SELECT` y `ORDER BY`), médicos de una especialidad (`JOIN` y `WHERE`) y citas de un paciente en un rango de fechas (`JOIN`, `WHERE` y `ORDER BY`). En nivel intermedio abarca la agenda de un médico en una fecha (`JOIN`, `WHERE` y `ORDER BY`), citas por especialidad y estado (`JOIN`, `GROUP BY` y `COUNT`), pacientes con más de tres citas en un periodo (`JOIN`, `GROUP BY` y `HAVING`) y médicos sin citas en un periodo (`LEFT JOIN` e `IS NULL`). En nivel avanzado incluye los diagnósticos más frecuentes (`JOIN`, `GROUP BY` y `ORDER BY`), el desglose de citas atendidas, canceladas y programadas (`LEFT JOIN`, `GROUP BY` y agregación condicional) y el reporte mensual de citas por especialidad (`JOIN`, `GROUP BY` y agregación condicional). Las siguientes capturas muestran el resultado de cada consulta.

![03_consulta_01](06_evidencias/03_consulta_01.png)

![04_consulta_02](06_evidencias/04_consulta_02.png)

![05_consulta_03](06_evidencias/05_consulta_03.png)

![06_consulta_04](06_evidencias/06_consulta_04.png)

![07_consulta_05](06_evidencias/07_consulta_05.png)

![08_consulta_06](06_evidencias/08_consulta_06.png)

![09_consulta_07](06_evidencias/09_consulta_07.png)

![10_consulta_08](06_evidencias/10_consulta_08.png)

![11_consulta_09](06_evidencias/11_consulta_09.png)

![12_consulta_10](06_evidencias/12_consulta_10.png)


# 8. Índices y EXPLAIN


Punto 8 del reporte técnico. El script es [`sql/04_indices.sql`](../sql/04_indices.sql): para cada índice corre el `EXPLAIN` de la consulta **antes**, crea el índice y vuelve a correr el `EXPLAIN` **después**.

Se ejecuta después de `01_ddl.sql`, `02_dml.sql` y `03_consultas.sql`. Los resultados de abajo salen de MySQL 8.0 con los datos de prueba (59 citas, 18 pacientes, 9 médicos).

---

## 1. Índices que ya existían

Antes de agregar índices hay que saber cuáles ya hay, para no repetirlos.

| Tipo | Índices |
|---|---|
| PK | `id_<tabla>` en cada tabla; `(id_medico, id_especialidad)` y `(id_consulta, id_diagnostico)` en las asociativas |
| UNIQUE | `paciente.correo`, `medico.cedula_profesional`, `medico.correo`, `especialidad.nombre`, `diagnostico.codigo`, `consulta.id_cita` |
| Creados por InnoDB para las FK de `cita` | `fk_cita_paciente (id_paciente)`, `fk_cita_especialidad (id_especialidad)`, `fk_cita_medico_especialidad (id_medico, id_especialidad)` |

InnoDB exige un índice en cada FK, y si no existe lo crea solo. La FK simple `fk_cita_medico` no tiene índice propio: usa `fk_cita_medico_especialidad`, porque `id_medico` es su primera columna.

**Lo que faltaba:** ningún índice de `cita` incluía `fecha_hora_inicio`, y `paciente` no tenía índice sobre el nombre. Casi todas las consultas filtran u ordenan por esas columnas.

---

## 2. Cómo leer el EXPLAIN

| Columna | Qué dice |
|---|---|
| `type` | Cómo se lee la tabla. De peor a mejor: `ALL` (toda la tabla) → `index` (todo el índice) → `range` (un rango del índice) → `ref` (las filas con un valor) → `eq_ref` (una fila por JOIN) → `const` |
| `key` | Índice que eligió MySQL. `NULL` = ninguno |
| `rows` | Filas que MySQL calcula que va a examinar |
| `Extra` | `Using filesort`: ordena aparte después de leer. `Using index`: todo sale del índice. `Using index condition`: filtra dentro del índice antes de ir a la tabla. `Using temporary`: arma una tabla temporal (por el `GROUP BY`) |

---

## 3. Los 4 índices adicionales

### Índice 1 · `idx_cita_medico_inicio (id_medico, fecha_hora_inicio)`

**Consulta:** 04, agenda de un médico para una fecha (también ayuda a la 07, médicos sin citas en un periodo, que une `cita` por médico y rango de fechas).

**Por qué:** la consulta pide `id_medico = 3` (igualdad) y un rango del 4 de noviembre, y ordena por hora. Con el índice de la FK, MySQL solo puede encontrar al médico: lee **todas** sus citas, descarta las de otros días y las ordena aparte.

| | `type` | `key` | `rows` | `Extra` |
|---|---|---|---|---|
| Antes | `ref` | `fk_cita_medico_especialidad` | 11 | Using where; **Using filesort** |
| Después | `range` | `idx_cita_medico_inicio` | **2** | Using index condition |

**Qué cambió:** pasó de revisar las 11 citas del médico a solo las 2 de ese día. Como dentro del índice las citas de cada médico ya están ordenadas por fecha, **desaparece el filesort**.

**Por qué no es un índice repetido:** comparte la primera columna con `fk_cita_medico_especialidad`, pero la segunda es distinta (`fecha_hora_inicio` en lugar de `id_especialidad`). El índice de la FK no sirve para el rango de fechas.

### Índice 2 · `idx_cita_paciente_inicio (id_paciente, fecha_hora_inicio)`

**Consulta:** 03, citas de un paciente en un rango de fechas (su historial).

**Por qué:** es el mismo patrón que el índice 1, pero por paciente: igualdad en `id_paciente`, rango y orden en `fecha_hora_inicio`.

| | `type` | `key` | `rows` | `Extra` |
|---|---|---|---|---|
| Antes | `ref` | `fk_cita_paciente` | 6 | Using where; **Using filesort** |
| Después | `range` | `idx_cita_paciente_inicio` | **4** | Using index condition |

**Qué cambió:** de 6 citas del paciente a las 4 de noviembre, ya en orden y sin filesort.

**Detalle importante:** este índice empieza con `id_paciente`, así que también sirve para la FK `fk_cita_paciente`. Cuando se crea, **MySQL borra solo el índice `fk_cita_paciente`** que había creado para la FK, porque ya no hace falta. Así no quedan dos índices que empiezan igual. La FK sigue funcionando: insertar una cita con un paciente que no existe da el error 1452.

### Índice 3 · `idx_cita_inicio (fecha_hora_inicio)`

**Consulta:** 06, pacientes con más de tres citas en un periodo (y cualquier filtro solo por periodo, como los reportes por mes).

**Por qué:** la consulta 06 filtra **solo por fechas**, sin paciente ni médico fijo. Los índices 1 y 2 tienen la fecha como **segunda** columna, y un índice compuesto solo se puede usar desde su primera columna (regla del prefijo izquierdo). Para buscar solo por fecha hace falta un índice que empiece por la fecha.

| | `type` | `key` | `rows` | `Extra` |
|---|---|---|---|---|
| Antes | `index` | `idx_cita_paciente_inicio` | 59 | Using where; Using index; Using temporary; Using filesort |
| Después | `range` | `idx_cita_inicio` | **15** | Using index condition; Using temporary; Using filesort |

**Qué cambió:** antes recorría el índice 2 **completo** (las 59 citas) y revisaba la fecha de cada una; después salta directo a las 15 citas de octubre.

**Lo que no cambia:** `Using temporary; Using filesort` siguen porque los provocan el `GROUP BY` por paciente y el `ORDER BY total_citas`, que es un `COUNT` que solo existe después de agrupar. Ningún índice puede tener ese orden.

### Índice 4 · `idx_paciente_apellidos (apellido_paterno, apellido_materno, nombres)`

**Consulta:** buscar un paciente por apellido (lo que hace recepción antes de registrar o agendar) y la consulta 01, directorio ordenado por apellido.

**Por qué:** `paciente` no tenía índice sobre el nombre. Las columnas van en el mismo orden del `ORDER BY` de la consulta 01.

Búsqueda `WHERE apellido_paterno = 'Balam'`:

| | `type` | `key` | `rows` | `Extra` |
|---|---|---|---|---|
| Antes | `ALL` | `NULL` | 18 | Using where |
| Después | `ref` | `idx_paciente_apellidos` | **1** | — |

**Qué cambió:** pasó de leer toda la tabla a ir directo al paciente.

**Consulta 01 tal cual:** sigue en `ALL` + `Using filesort`. Con solo 18 pacientes y la consulta pidiendo casi todas las columnas, a MySQL le sale más barato leer la tabla y ordenarla en memoria que recorrer el índice e ir a la tabla por cada fila. Con miles de pacientes, o con `LIMIT` (por ejemplo, paginar el directorio), sí usaría el índice para evitar el ordenamiento. El optimizador decide según el **costo estimado**, no solo porque el índice exista.

---

## 4. Resumen

| Índice | Columnas | Consulta | Antes | Después |
|---|---|---|---|---|
| `idx_cita_medico_inicio` | `id_medico, fecha_hora_inicio` | 04 (y 07) | `ref`, 11 filas, filesort | `range`, 2 filas, sin filesort |
| `idx_cita_paciente_inicio` | `id_paciente, fecha_hora_inicio` | 03 | `ref`, 6 filas, filesort | `range`, 4 filas, sin filesort |
| `idx_cita_inicio` | `fecha_hora_inicio` | 06 | `index`, 59 filas | `range`, 15 filas |
| `idx_paciente_apellidos` | `apellido_paterno, apellido_materno, nombres` | búsqueda por apellido (y 01) | `ALL`, 18 filas | `ref`, 1 fila |

Índices finales de `cita`: `PRIMARY`, `fk_cita_especialidad`, `fk_cita_medico_especialidad`, `idx_cita_medico_inicio`, `idx_cita_paciente_inicio`, `idx_cita_inicio`.

---

## 5. Decisiones y límites

- **Orden de columnas en los compuestos:** primero la que se compara con `=` (médico o paciente) y después la del rango y del `ORDER BY` (fecha). Al revés (`fecha, id_medico`) el índice solo aprovecharía el rango de fechas y tendría que revisar a todos los médicos de ese día.
- **Costo de los índices:** cada índice ocupa espacio y hace un poco más lentos los `INSERT` y `UPDATE` de `cita`, porque MySQL también tiene que actualizar el índice. Se agregaron solo los que usan consultas reales del sistema.
- **Pocos datos:** con 59 citas las diferencias de tiempo no se notan; lo que se compara es el **plan** (`type`, `rows`, filesort). Con miles de citas la diferencia entre leer 11 o 2 filas, o 59 o 15, crece en la misma proporción.
- **Trigger anti-traslape:** su búsqueda (`id_medico = ? AND inicio < nuevo_fin AND nuevo_inicio < fin`) también puede usar `idx_cita_medico_inicio`, pero solo tiene una cota superior sobre `fecha_hora_inicio`, así que recorre todas las citas anteriores del médico. Con los datos de prueba MySQL prefiere el índice de la FK. Para un hospital real se podría limitar la búsqueda a un día (`fecha_hora_inicio > nuevo_inicio - INTERVAL 1 DAY`) si hubiera una duración máxima de cita.
- **Reportes completos (05, 08, 09, 10):** leen todas las citas para contarlas, así que un índice no reduce las filas leídas.

---

## 6. Cómo reproducirlo

```bash
mysql -u root -p < sql/01_ddl.sql
mysql -u root -p < sql/02_dml.sql
mysql -u root -p < sql/03_consultas.sql
mysql -u root -p -t < sql/04_indices.sql
```

El `-t` muestra los resultados en tabla. En MySQL Workbench se puede ver el plan de forma gráfica con *Query → Explain Current Statement*. Las capturas van en `docs/06_evidencias/` (ISS-14).

![13_idx_cita_medico_inicio_antes](06_evidencias/13_idx_cita_medico_inicio_antes.png)

![14_idx_cita_medico_inicio_despues](06_evidencias/14_idx_cita_medico_inicio_despues.png)

![15_idx_cita_paciente_inicio_antes](06_evidencias/15_idx_cita_paciente_inicio_antes.png)

![16_idx_cita_paciente_inicio_despues](06_evidencias/16_idx_cita_paciente_inicio_despues.png)

![17_idx_cita_inicio_antes](06_evidencias/17_idx_cita_inicio_antes.png)

![18_idx_cita_inicio_despues](06_evidencias/18_idx_cita_inicio_despues.png)

![19_idx_paciente_apellidos_antes](06_evidencias/19_idx_paciente_apellidos_antes.png)

![20_idx_paciente_apellidos_despues](06_evidencias/20_idx_paciente_apellidos_despues.png)


# 9. Evidencias de ejecución

El guion `sql/05_demo.sql` se ejecuta tras los scripts 01 a 04 y dura de tres a cinco minutos. En el paso 1 crea una especialidad, un médico y un paciente nuevos. En el paso 2 programa dos citas no traslapadas para el médico nuevo. En el paso 3 intenta una cita traslapada; el disparador la rechaza con SQLSTATE 45000 y no se guarda. En el paso 4 marca una cita como atendida y la otra como cancelada. En el paso 5 registra la consulta de la cita atendida con dos diagnósticos: Z00.0 Examen médico general y R51 Cefalea. En el paso 6 intenta una segunda consulta para la misma cita y `uq_consulta_cita` la rechaza con SQLSTATE 23000. En el paso 7 muestra el historial del paciente, la agenda del médico, el total de citas por especialidad y estado, e indicadores de citas por médico. Las siguientes capturas muestran cada paso.

![21_demo_paso1_registros](06_evidencias/21_demo_paso1_registros.png)

![22_demo_paso2_citas](06_evidencias/22_demo_paso2_citas.png)

![23_trigger_rechaza_traslape](06_evidencias/23_trigger_rechaza_traslape.png)

![24_demo_paso4_estados](06_evidencias/24_demo_paso4_estados.png)

![25_demo_paso5_consulta](06_evidencias/25_demo_paso5_consulta.png)

![26_demo_paso6_unique](06_evidencias/26_demo_paso6_unique.png)

![27_demo_paso7_historial](06_evidencias/27_demo_paso7_historial.png)

![28_demo_paso7_agenda](06_evidencias/28_demo_paso7_agenda.png)

![29_demo_paso7_por_estado](06_evidencias/29_demo_paso7_por_estado.png)

![30_demo_paso7_indicadores](06_evidencias/30_demo_paso7_indicadores.png)

