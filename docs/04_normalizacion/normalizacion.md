# Normalización hasta 3FN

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
