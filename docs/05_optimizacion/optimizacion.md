# Índices y optimización

Punto 8 del reporte técnico. El script es [`sql/04_indices.sql`](../../sql/04_indices.sql): para cada índice corre el `EXPLAIN` de la consulta **antes**, crea el índice y vuelve a correr el `EXPLAIN` **después**.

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
