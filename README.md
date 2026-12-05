# Sistema de gestión hospitalaria y citas médicas

Proyecto integrador de **Diseño de Bases de Datos** · Equipo 1 · FMAT-UADY

Base de datos relacional en **MySQL 8** para centralizar pacientes, médicos, especialidades, citas y consultas de un hospital: controla la agenda de los médicos (sin citas traslapadas) y conserva el historial de atención.

> El proyecto no tiene frontend ni backend: la demostración se hace ejecutando los scripts de `sql/` en MySQL (consola o MySQL Workbench).

---

## Equipo

| Integrante | GitHub | Responsable de |
|---|---|---|
| Luis Adrian Villanueva Valdivia | [@Luis-villanueva-valdivia](https://github.com/Luis-villanueva-valdivia) | Repositorio, decisiones de diseño, DDL, trigger anti-traslape, 10 consultas, índices + EXPLAIN, prueba final |
| Oswaldo | [@oswaldo-castillo](https://github.com/oswaldo-castillo) | Diagrama ER, modelo relacional, datos de prueba (DML), script de demo, guía de defensa, presentación |
| Jose Armando | [@Jose-Ontiveros](https://github.com/Jose-Ontiveros) | Análisis de requerimientos, normalización, evidencias, reporte técnico, presentación |

**Exposición y entrega:** miércoles 9 de diciembre de 2026.

---

## Estructura del repositorio

```
├── README.md
├── .github/pull_request_template.md
├── docs/
│   ├── convenciones.md          # reglas del equipo: ramas, commits, PR, SQL
│   ├── planeacion.md            # issues, dependencias y calendario
│   ├── actividad/               # documento de la actividad
│   ├── 01_analisis/             # problema, actores, requerimientos, reglas de negocio
│   ├── 02_diagrama_ER/          # diagrama entidad-relación
│   ├── 03_modelo_relacional/    # tablas, PK, FK y restricciones
│   ├── 04_normalizacion/        # normalización hasta 3FN
│   ├── 05_optimizacion/         # índices y EXPLAIN
│   ├── 06_evidencias/           # capturas de ejecución
│   └── 07_guia_defensa.md       # respuestas a las preguntas de la defensa
├── sql/
│   ├── 01_ddl.sql               # base de datos, tablas, restricciones y trigger
│   ├── 02_dml.sql               # datos de prueba
│   ├── 03_consultas.sql         # las 10 consultas obligatorias
│   ├── 04_indices.sql           # índices y EXPLAIN antes/después
│   └── 05_demo.sql              # guion de la demostración
└── presentacion/
```

---

## Cómo ejecutar

Requisitos: **MySQL 8.0** o superior (MySQL Workbench es opcional).

Los scripts se ejecutan **en orden** y funcionan sobre un servidor sin la base creada (`01_ddl.sql` empieza con `DROP DATABASE IF EXISTS`, así que se puede volver a correr desde cero):

```bash
mysql -u root -p < sql/01_ddl.sql
mysql -u root -p < sql/02_dml.sql
mysql -u root -p < sql/03_consultas.sql
mysql -u root -p < sql/04_indices.sql
mysql -u root -p < sql/05_demo.sql
```

En MySQL Workbench: *File → Open SQL Script*, abrir cada archivo en el mismo orden y ejecutarlo con el rayo ⚡.

---

## Decisiones de diseño

Acordadas por el equipo el 4 de diciembre de 2026 (ISS-02), por unanimidad. La documentación y el DDL deben decir lo mismo: si algo cambia, se actualiza esta tabla en el mismo PR.

| Tema | Decisión | Por qué |
|---|---|---|
| Estados de una cita | `programada`, `atendida`, `cancelada` (columna `estado` con `ENUM` + valor por defecto `programada`) | Son los tres estados que piden las reglas de negocio y la consulta 9 (*pendiente* = `programada`). Un estado extra como *no asistió* no lo pide ninguna consulta. |
| Hora de la cita | `fecha_hora_inicio` y `fecha_hora_fin` (`DATETIME`), con `CHECK (fecha_hora_fin > fecha_hora_inicio)` | Permite citas de distinta duración y hace posible comparar intervalos para detectar traslapes. |
| Regla de no traslape | Dos citas del **mismo médico** se traslapan si `inicio_A < fin_B` **y** `inicio_B < fin_A`. Las citas `cancelada` no cuentan. Una cita que termina justo cuando empieza otra no es traslape. Se valida con triggers `BEFORE INSERT` y `BEFORE UPDATE` en `cita`. | Un `CHECK` no puede comparar contra otras filas; el trigger sí. Ignorar las canceladas libera el horario. |
| Especialidad de la cita (6.ª relación) | La cita guarda `id_especialidad`. Además de las FK simples a `medico` y a `especialidad`, lleva una FK compuesta `(id_medico, id_especialidad)` → `medico_especialidad`. | Un médico puede tener varias especialidades: sin este dato no se sabe de cuál fue la cita (consultas 5 y 10). La FK compuesta garantiza que el médico **sí tenga** esa especialidad. Agrega la relación Especialidad 1:N Cita. |
| Reprogramar una cita | Se actualizan `fecha_hora_inicio` y `fecha_hora_fin` en **la misma fila**, solo si la cita está `programada`. El trigger de `UPDATE` vuelve a validar el traslape. | Conserva el mismo `id_cita` y evita citas canceladas que en realidad fueron movidas, lo que inflaría los conteos de canceladas. |
| Bajas y `ON DELETE` | Paciente y médico **no se borran**: tienen una columna `activo` (`BOOLEAN`, por defecto `TRUE`) y se marcan como inactivos. Todas las FK usan `ON DELETE RESTRICT`, así que la base no deja borrar un registro que tenga citas, consultas o diagnósticos asociados. | El historial clínico no se debe perder. `RESTRICT` impide borrados accidentales; `activo` permite dar de baja sin romper la historia. |
| Diagnósticos | Catálogo `diagnostico` con `codigo` (estilo CIE-10, `UNIQUE`) y `nombre`. La consulta los asocia por medio de `consulta_diagnostico`. | Evita escribir el mismo diagnóstico de formas distintas y permite contar los más frecuentes (consulta 8). |
| Llaves de las tablas asociativas | `medico_especialidad` y `consulta_diagnostico` usan **PK compuesta** por las dos FK. Las demás tablas usan `id_<tabla>` `AUTO_INCREMENT`. | La PK compuesta impide registrar dos veces la misma pareja (el mismo médico en la misma especialidad, el mismo diagnóstico en la misma consulta). |
| Entidades adicionales | **Ninguna.** Se trabaja con las 8 entidades sugeridas. | Las 8 entidades cubren todos los requerimientos y las 10 consultas. |

### Conteo de relaciones (lista de verificación del documento)

| # | Relación | Cardinalidad | Cómo se implementa |
|---|---|---|---|
| 1 | Paciente — Cita | 1:N | FK `cita.id_paciente` |
| 2 | Médico — Cita | 1:N | FK `cita.id_medico` |
| 3 | Especialidad — Cita | 1:N | FK `cita.id_especialidad` (+ FK compuesta a `medico_especialidad`) |
| 4 | Médico — Especialidad | N:M | Tabla asociativa `medico_especialidad` |
| 5 | Cita — Consulta | 1:0..1 | FK `consulta.id_cita` con `UNIQUE` |
| 6 | Consulta — Diagnóstico | N:M | Tabla asociativa `consulta_diagnostico` |

**Total:** 6 relaciones (mínimo 6) · 3 de 1:N (mínimo 3) · 2 de N:M (mínimo 2) · 8 entidades (mínimo 6). ✅

**Cardinalidades opcionales que hay que explicar por escrito:** una cita puede no tener consulta (si está `programada` o `cancelada`), y un médico puede no tener citas en un periodo (consulta 7).

---

## Plan de trabajo

| # | Issue | Responsable | Milestone |
|---|---|---|---|
| 1 | Convenciones, ramas y tablero | Luis | 1. Preparación |
| 2 | Decisiones de diseño | Luis | 1. Preparación |
| 3 | Instalar MySQL 8 y probar el entorno | Todos | 1. Preparación |
| 4 | Análisis de requerimientos | Jose Armando | 2. Diseño |
| 5 | Diagrama entidad-relación | Oswaldo | 2. Diseño |
| 6 | Modelo relacional | Oswaldo (con Luis) | 2. Diseño |
| 7 | Normalización hasta 3FN | Jose Armando | 2. Diseño |
| 8 | Script DDL | Luis | 2. Diseño |
| 9 | Trigger anti-traslape | Luis | 2. Diseño |
| 10 | Datos de prueba (DML) | Oswaldo | 3. Implementación |
| 11 | Las 10 consultas obligatorias | Luis | 3. Implementación |
| 12 | Índices y EXPLAIN | Luis | 3. Implementación |
| 13 | Script de demostración | Oswaldo | 3. Implementación |
| 14 | Evidencias de ejecución | Jose Armando | 3. Implementación |
| 15 | Reporte técnico integrado | Jose Armando | 4. Entrega |
| 16 | Presentación | Oswaldo y Jose Armando | 4. Entrega |
| 17 | Guía de defensa | Oswaldo | 4. Entrega |
| 18 | Prueba desde cero, release y entrega | Luis | 4. Entrega |

Dependencias, calendario y tablero: [`docs/planeacion.md`](docs/planeacion.md).
Reglas para trabajar: [`docs/convenciones.md`](docs/convenciones.md).
