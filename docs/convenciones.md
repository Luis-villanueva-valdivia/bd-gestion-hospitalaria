# Convenciones del equipo

Reglas para trabajar en este repositorio. Si algo no está aquí, se pregunta en el grupo antes de hacerlo.

---

## 1. Entorno y versiones

| Herramienta | Versión | Notas |
|---|---|---|
| MySQL Server | 8.0 o superior | Motor **InnoDB**, juego de caracteres **utf8mb4** |
| MySQL Workbench | 8.0 (opcional) | Para el diagrama ER y el EXPLAIN visual |
| Git | cualquiera reciente | |
| Codificación de archivos | UTF-8 sin BOM | Saltos de línea LF |

Ejecutar los scripts (igual en Windows, macOS y Linux, desde la raíz del repo):

```bash
mysql -u root -p < sql/01_ddl.sql
mysql -u root -p < sql/02_dml.sql
mysql -u root -p < sql/03_consultas.sql
mysql -u root -p < sql/04_indices.sql
mysql -u root -p < sql/05_demo.sql
```

> En Windows, si `mysql` no se reconoce, usa la ruta completa (`"C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe"`) o abre los scripts en Workbench.

---

## 2. Estructura del repositorio

| Carpeta / archivo | Qué va ahí |
|---|---|
| `docs/actividad/` | Documento de la actividad (no se modifica) |
| `docs/01_analisis/` | Problema, actores, ≥ 10 requerimientos funcionales y reglas de negocio |
| `docs/02_diagrama_ER/` | Diagrama entidad-relación (imagen + archivo fuente) |
| `docs/03_modelo_relacional/` | Tablas, atributos, PK, FK y restricciones |
| `docs/04_normalizacion/` | Normalización 1FN → 2FN → 3FN con justificaciones |
| `docs/05_optimizacion/` | Índices, EXPLAIN antes/después y análisis |
| `docs/06_evidencias/` | Capturas de ejecución nombradas `NN_descripcion.png` |
| `docs/07_guia_defensa.md` | Respuestas a las preguntas sugeridas para la defensa |
| `docs/Reporte_Tecnico.*` | Reporte final que integra los 9 puntos |
| `sql/` | Scripts `01` a `05`, se ejecutan en ese orden |
| `presentacion/` | Diapositivas de la exposición |

---

## 3. Ramas

```
main      ← solo recibe develop al entregar (etiqueta v1.0.0)
develop   ← integración, rama predeterminada
  └── tipo/iss-XX-descripcion
```

Tipos de rama: `feat`, `fix`, `refactor`, `test`, `docs`, `chore`.

Ejemplos:

- `feat/iss-08-ddl-tablas`
- `feat/iss-09-trigger-traslape`
- `docs/iss-07-normalizacion`

**Nunca se trabaja directo en `develop` ni en `main`.** Las dos ramas están protegidas.

---

## 4. Commits

Formato:

```
tipo: descripción en imperativo (iss-XX)
```

- 72 caracteres o menos, en minúsculas, sin punto final.
- Un paso, un commit. Cada commit deja los scripts ejecutables.
- Los PR se fusionan con **squash**, así que el **título del PR** sigue el mismo formato.

Ejemplos:

```
feat: crear tablas paciente, medico y especialidad (iss-08)
feat: agregar trigger que rechaza citas traslapadas (iss-09)
docs: justificar 2fn de medico_especialidad (iss-07)
fix: corregir fk de consulta_diagnostico (iss-08)
```

---

## 5. Flujo de trabajo y PR

> [!CAUTION]
> **Dependencias:** muchos issues no se pueden empezar hasta que otro esté **fusionado en `develop`** (no basta con que tenga PR abierto). Revisa la sección *"No empieces hasta que se fusione"* de tu issue.

1. **Revisa las dependencias** de tu issue. Si alguna no está fusionada, espera.
2. Mueve tu issue a **En progreso** en el tablero.
3. Crea tu rama desde `develop` actualizado:
   ```bash
   git switch develop
   git pull
   git switch -c feat/iss-XX-descripcion
   ```
4. Haz cambios pequeños, con commits en el formato.
5. **Prueba**: corre los scripts en orden sobre una base vacía.
6. Trae lo último de `develop` antes de abrir el PR:
   ```bash
   git pull origin develop
   ```
7. Abre el PR hacia `develop` con `Closes #XX` y llena la plantilla. Mueve el issue a **En revisión**.
8. Espera la aprobación del revisor (sección 6).
9. **El autor** fusiona con *Squash and merge* y la rama se borra sola.
10. **Avisa en los issues que desbloqueas**: comenta que ya está fusionado, quítales el label `estado:bloqueado` y muévelos a **Por hacer**.

---

## 6. Revisión cruzada

| Autor del PR | Revisa |
|---|---|
| Luis | Oswaldo |
| Oswaldo | Jose Armando |
| Jose Armando | Luis |

- Si el revisor no contesta en **6 horas**, cualquier otro integrante puede aprobar.
- **Nadie aprueba su propio PR.**
- El revisor comprueba que los scripts corran y que el PR cumpla los criterios de aceptación del issue.

---

## 7. Lo que pide la actividad sobre los scripts

### Comentario obligatorio en cada consulta (`sql/03_consultas.sql`)

Cada una de las 10 consultas lleva encima un bloque con este formato exacto:

```sql
-- ============================================================
-- Consulta 06 · Nivel: intermedio
-- Qué resuelve: pacientes con más de tres citas en un periodo.
-- Técnica: JOIN + GROUP BY + HAVING
-- Por qué: HAVING filtra después de agrupar; WHERE no puede
--          filtrar por COUNT(*).
-- ============================================================
SELECT ...;
```

Niveles: **básico** (1–3), **intermedio** (4–7), **avanzado** (8–10). Las consultas van de menor a mayor dificultad.

### Cabecera de cada script

```sql
-- ============================================================
-- Proyecto: Sistema de gestión hospitalaria y citas médicas
-- Archivo:  01_ddl.sql
-- Contenido: creación de la base, tablas, restricciones y trigger
-- Ejecutar después de: (ninguno)
-- ============================================================
```

### Índices (`sql/04_indices.sql`)

Mínimo **3 índices adicionales** (además de PK, FK y UNIQUE). Cada uno con:

1. El comentario de qué consulta acelera y por qué esa columna.
2. `EXPLAIN` de la consulta **antes** de crear el índice.
3. `CREATE INDEX ...`
4. `EXPLAIN` **después**, y el análisis en `docs/05_optimizacion/` (tipo de acceso, filas examinadas, `key` usada).

---

## 8. Orden de trabajo y dueños de archivo

| Entregable | Issue | Responsable | Archivo | Depende de |
|---|---|---|---|---|
| Decisiones de diseño | ISS-02 | Luis (con todos) | `README.md` (tabla de decisiones) | — |
| Análisis | ISS-04 | Jose Armando | `docs/01_analisis/` | — |
| Diagrama ER | ISS-05 | Oswaldo | `docs/02_diagrama_ER/` | ISS-02 |
| Modelo relacional | ISS-06 | Oswaldo (con Luis) | `docs/03_modelo_relacional/` | ISS-05 |
| Normalización | ISS-07 | Jose Armando | `docs/04_normalizacion/` | ISS-06 |
| DDL | ISS-08 | Luis | `sql/01_ddl.sql` (tablas) | ISS-06 |
| Trigger | ISS-09 | Luis | `sql/01_ddl.sql` (**al final** del archivo) | ISS-08 |
| DML | ISS-10 | Oswaldo | `sql/02_dml.sql` | ISS-09 |
| Consultas | ISS-11 | Luis | `sql/03_consultas.sql` | ISS-08 |
| Índices + EXPLAIN | ISS-12 | Luis | `sql/04_indices.sql`, `docs/05_optimizacion/` | ISS-10, ISS-11 |
| Demo | ISS-13 | Oswaldo | `sql/05_demo.sql` | ISS-10, ISS-11 |
| Evidencias | ISS-14 | Jose Armando | `docs/06_evidencias/` | ISS-12, ISS-13 |
| Reporte técnico | ISS-15 | Jose Armando | `docs/Reporte_Tecnico.*` | ISS-04, ISS-07, ISS-14 |
| Presentación | ISS-16 | Oswaldo y Jose Armando | `presentacion/` | ISS-13 |
| Guía de defensa | ISS-17 | Oswaldo | `docs/07_guia_defensa.md` | ISS-07, ISS-12 |
| Entrega | ISS-18 | Luis | etiqueta `v1.0.0` | ISS-15, ISS-16, ISS-17 |

Cadenas principales:

```
ISS-02 → ISS-05 → ISS-06 → ISS-08 → ISS-09 → ISS-10 → ISS-12 → ISS-14 → ISS-15 → ISS-18
                           ISS-06 → ISS-07 ─────────────────────────────┘
                                    ISS-08 → ISS-11 → ISS-12 / ISS-13
```

El detalle con el porqué de cada dependencia está en [`planeacion.md`](planeacion.md).

> Solo el dueño edita su archivo. Si necesitas cambiar un archivo de otro (por ejemplo, una columna del DDL), pídelo en su issue.

---

## 9. Nombres en SQL

| Elemento | Formato | Ejemplo |
|---|---|---|
| Base de datos | `snake_case` | `gestion_hospitalaria` |
| Tablas | singular, `snake_case`, español sin acentos | `paciente`, `medico_especialidad` |
| Columnas | `snake_case`, sin acentos | `fecha_hora_inicio`, `apellido_paterno` |
| Llave primaria | `id_<tabla>`, `INT UNSIGNED AUTO_INCREMENT` | `id_paciente` |
| PK de tabla asociativa | compuesta por sus dos FK | `PRIMARY KEY (id_medico, id_especialidad)` |
| Llave foránea | mismo nombre que la PK a la que apunta | `cita.id_paciente` |
| Restricción PK | `pk_<tabla>` | `pk_paciente` |
| Restricción FK | `fk_<tabla>_<referencia>` | `fk_cita_paciente` |
| UNIQUE | `uq_<tabla>_<columnas>` | `uq_consulta_id_cita` |
| CHECK | `chk_<tabla>_<regla>` | `chk_cita_horario` |
| Índice | `idx_<tabla>_<columnas>` | `idx_cita_medico_fecha` |
| Trigger | `trg_<tabla>_<momento>_<evento>` | `trg_cita_before_insert` |

Palabras clave de SQL en **MAYÚSCULAS** (`SELECT`, `JOIN`, `WHERE`), nombres en minúsculas.

---

## 10. Estándares y reglas no negociables

### Reglas del documento de la actividad

- **No se aceptan relaciones N:M sin tabla asociativa.**
- **Las consultas deben ejecutarse sobre la base implementada.**
- **La documentación no puede contradecir el diseño físico** (lo que dice el reporte debe ser exactamente lo que hace el DDL).
- El modelo debe tener **≥ 6 entidades principales**, **≥ 6 relaciones**, **≥ 3 relaciones 1:N** y **≥ 2 N:M**.
- Todas las tablas con **PK** y todas las relaciones con **FK**.
- Normalización justificada hasta **3FN**.
- Las restricciones deben corresponder a reglas de negocio y dominios.
- **≥ 3 índices adicionales** justificados, con EXPLAIN documentado.
- Datos de prueba **ficticios**, coherentes y suficientes para todas las consultas.
- **Cada integrante debe poder explicar** el modelo conceptual, el lógico, las restricciones y el SQL.

### Reglas de negocio del escenario (Equipo 1)

- Cada cita se asigna a un paciente y a un médico.
- Un médico puede estar adscrito a varias especialidades y una especialidad puede contar con varios médicos.
- Una cita cancelada no se considera atendida.
- Una cita puede generar como máximo un registro de consulta; una consulta puede contener varios diagnósticos.
- El horario de un médico no debe admitir citas traslapadas, según la regla temporal que defina el equipo.

### Estándares de SQL

- Todas las tablas con `ENGINE=InnoDB DEFAULT CHARSET=utf8mb4`.
- Todas las restricciones **con nombre** (sección 9), para que los errores digan qué regla falló.
- `NOT NULL` en todo lo que la regla de negocio exige.
- Dominios con `CHECK` o `ENUM`: `cita.estado` es `ENUM('programada','atendida','cancelada')` y `CHECK (fecha_hora_fin > fecha_hora_inicio)`.
- El historial clínico no se borra: **todas** las FK con `ON DELETE RESTRICT`; paciente y médico se dan de baja con `activo = FALSE`.
- Las decisiones de diseño acordadas están en la tabla del `README.md`; el DDL y los documentos las siguen al pie de la letra.
- `01_ddl.sql` empieza con `DROP DATABASE IF EXISTS` y `CREATE DATABASE`, para poder correrlo desde cero.

---

## 11. Pruebas

- Antes de abrir un PR, corre **todos** los scripts en orden sobre una base vacía. Si alguno falla, el PR no se abre.
- Los datos de prueba (`02_dml.sql`) deben hacer que **las 10 consultas den resultados**. Como mínimo:
  - un paciente con **más de 3 citas** en un periodo (consulta 6);
  - un médico **sin citas** en un periodo (consulta 7);
  - citas **atendidas, canceladas y pendientes** (consultas 5 y 9);
  - citas en **varios meses** (consulta 10);
  - diagnósticos repetidos en varias consultas (consulta 8);
  - un médico con **dos especialidades**.
- El trigger se prueba con un `INSERT` que debe **fallar** (cita traslapada) y otro que debe pasar.
- Las capturas de cada ejecución van en `docs/06_evidencias/` con el nombre `NN_descripcion.png` (por ejemplo, `03_trigger_rechaza_traslape.png`).

---

## 12. Otras reglas

- No se modifica `docs/actividad/`.
- Las carpetas vacías llevan `.gitkeep`; se borra cuando la carpeta tenga su primer archivo.
- No se suben volcados ni respaldos de Workbench (ver `.gitignore`).
- `main` y `develop` están protegidas: sin borrado, sin *force push* y con PR + **1 aprobación**.
- Cuando cambie una decisión de diseño, se actualiza la tabla del `README.md` **y** los documentos que la mencionan en el mismo PR.
