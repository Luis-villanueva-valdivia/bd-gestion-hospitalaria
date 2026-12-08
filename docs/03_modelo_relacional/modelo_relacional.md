# ISS-06 — Modelo relacional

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
