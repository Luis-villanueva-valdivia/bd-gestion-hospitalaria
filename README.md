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

Se definen en el issue **ISS-02** y se registran aquí. La documentación y el DDL deben decir lo mismo.

| Tema | Decisión |
|---|---|
| Estados de una cita | *pendiente* |
| Duración de una cita | *pendiente* |
| Regla de no traslape | *pendiente* |
| Especialidad de la cita (6.ª relación) | *pendiente* |
| Reprogramar una cita | *pendiente* |
| Comportamiento al borrar (`ON DELETE`) | *pendiente* |
| Entidades adicionales | *pendiente* |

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
