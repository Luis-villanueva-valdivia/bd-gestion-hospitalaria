# Guía de defensa individual — Sistema de gestión hospitalaria

**Issue:** ISS-17  
**Responsable:** Oswaldo  
**Base técnica:** `docs/03_modelo_relacional/modelo_relacional.md`, `docs/04_normalizacion/normalizacion.md`, `sql/01_ddl.sql`, `sql/03_consultas.sql`, `sql/04_indices.sql` y `docs/05_optimizacion/optimizacion.md`.

Esta guía reúne respuestas para las preguntas de defensa con los nombres, reglas y ejemplos reales del proyecto. Está escrita para estudiar y explicar; no es necesario memorizarla palabra por palabra.

## 1. ¿Por qué se creó cada entidad?

El modelo tiene ocho tablas. Cada una representa un concepto distinto y evita mezclar información que tiene reglas propias.

| Tabla | ¿Por qué existe? | Ejemplo concreto |
|---|---|---|
| `paciente` | Guarda los datos de identificación y contacto del paciente una sola vez, sin repetirlos en cada cita. | `id_paciente` identifica a Andrea Balam; sus datos personales se consultan desde esta tabla. |
| `medico` | Guarda los datos del personal médico y su cédula profesional. | `id_medico` identifica a Mariana Chan; `cedula_profesional` es única y obligatoria. |
| `especialidad` | Mantiene un catálogo único de especialidades, evitando escribir el mismo nombre de distintas maneras. | La especialidad `Medicina General` tiene un solo registro en el catálogo. |
| `medico_especialidad` | Representa qué especialidades tiene cada médico y resuelve la relación N:M. | Mariana Chan (`id_medico = 2`) está asociada con Medicina General (`id_especialidad = 1`) y Pediatría (`id_especialidad = 3`). |
| `cita` | Registra la programación de una atención: paciente, médico, especialidad, horario, motivo y estado. | La cita 27 relaciona a un paciente con un médico, una especialidad y un horario concreto. |
| `consulta` | Guarda la atención clínica que se genera a partir de una cita. Se separa porque puede haber citas sin consulta. | Una cita atendida puede tener su registro de consulta; una cita cancelada puede no tenerlo. |
| `diagnostico` | Mantiene un catálogo de diagnósticos con código único y nombre. | El código `I10` identifica Hipertensión esencial (primaria). |
| `consulta_diagnostico` | Relaciona las consultas con sus diagnósticos y resuelve la relación N:M. | Una consulta puede asociarse con `I10` y `E11.9`; cada diagnóstico puede aparecer en distintas consultas. |

**Idea clave para explicar:** no creamos una tabla por cada dato, sino por cada concepto que necesita identificarse, relacionarse o tener reglas propias.

## 2. ¿Qué regla de negocio representa cada relación?

| Relación | Cardinalidad | Regla de negocio | Implementación |
|---|---|---|---|
| Paciente — Cita | 1:N | Un paciente puede registrar cero o muchas citas; cada cita pertenece a un paciente. | `cita.id_paciente` referencia a `paciente.id_paciente`. |
| Médico — Cita | 1:N | Un médico puede tener cero o muchas citas; cada cita se asigna a un médico. | `cita.id_medico` referencia a `medico.id_medico`. |
| Especialidad — Cita | 1:N | Una especialidad puede aparecer en muchas citas; cada cita registra una especialidad. | `cita.id_especialidad` referencia a `especialidad.id_especialidad`. |
| Médico — Especialidad | N:M | Un médico puede tener varias especialidades y una especialidad puede contar con varios médicos. | Tabla asociativa `medico_especialidad`. |
| Cita — Consulta | 1:0..1 | Una cita puede no generar consulta o generar como máximo una; una consulta siempre pertenece a una cita. | `consulta.id_cita` es FK `NOT NULL` y `UNIQUE`. |
| Consulta — Diagnóstico | N:M | Una consulta puede tener varios diagnósticos y un diagnóstico puede aparecer en varias consultas. | Tabla asociativa `consulta_diagnostico`. |

### ¿Por qué algunas relaciones son opcionales?

- **Paciente–Cita:** un paciente puede existir aunque todavía no tenga citas.
- **Médico–Cita:** un médico puede estar registrado aunque no tenga citas en un periodo.
- **Cita–Consulta:** una cita programada o cancelada puede no haber generado una consulta. La relación inversa sí es obligatoria: no puede existir una consulta sin una cita.

## 3. ¿Por qué una relación es 1:N o N:M?

- **1:N:** un registro del lado uno puede relacionarse con varios registros del lado muchos, pero cada registro del lado muchos apunta a uno solo. Por ejemplo, un paciente puede tener varias citas, pero cada cita tiene un solo `id_paciente`.
- **N:M:** varios registros de ambos lados pueden relacionarse entre sí. Por ejemplo, un médico puede tener varias especialidades y cada especialidad puede tener varios médicos.
- **1:0..1:** del lado de la cita puede haber cero o una consulta; del lado de consulta debe existir exactamente una cita.

La cardinalidad no es decorativa: define qué combinaciones de registros permite el diseño y qué restricciones deben implementarse.

## 4. ¿Cómo se resolvieron las relaciones N:M?

Una relación N:M no se implementa directamente como una sola FK. Se crea una tabla asociativa que guarda las llaves de las dos entidades relacionadas.

### Médico — Especialidad

`medico_especialidad(id_medico, id_especialidad)`

- `id_medico` referencia a `medico`.
- `id_especialidad` referencia a `especialidad`.
- Ambas columnas forman la PK compuesta.

Ejemplo: Mariana Chan (`id_medico = 2`) tiene dos filas: `(2, 1)` para Medicina General y `(2, 3)` para Pediatría.

### Consulta — Diagnóstico

`consulta_diagnostico(id_consulta, id_diagnostico)`

- `id_consulta` referencia a `consulta`.
- `id_diagnostico` referencia a `diagnostico`.
- Ambas columnas forman la PK compuesta.

Ejemplo: una consulta puede tener una fila para el diagnóstico `I10` y otra para `E11.9`. La misma clave de diagnóstico se puede utilizar en distintas consultas.

En ambos casos, la PK compuesta evita repetir la misma pareja dentro de la tabla asociativa.

## 5. ¿Cuál es la llave primaria de cada tabla y por qué?

La PK identifica de forma única cada fila. Las seis tablas principales usan un identificador `INT UNSIGNED AUTO_INCREMENT`; las dos tablas asociativas usan una PK compuesta.

| Tabla | PK | Motivo |
|---|---|---|
| `paciente` | `id_paciente` | Identifica a cada paciente independientemente de sus datos personales. |
| `medico` | `id_medico` | Identifica a cada médico. La cédula profesional también es `UNIQUE` y `NOT NULL`. |
| `especialidad` | `id_especialidad` | Identifica cada entrada del catálogo; `nombre` también es único. |
| `medico_especialidad` | (`id_medico`, `id_especialidad`) | La pareja identifica una adscripción y evita duplicarla. |
| `cita` | `id_cita` | Identifica cada cita, aunque cambie de estado o se reprograme. |
| `consulta` | `id_consulta` | Identifica cada registro de atención. Además, `id_cita` es único. |
| `diagnostico` | `id_diagnostico` | Identifica cada diagnóstico; `codigo` también es único. |
| `consulta_diagnostico` | (`id_consulta`, `id_diagnostico`) | Identifica cada asociación entre consulta y diagnóstico y evita repetirla. |

**Otras claves únicas del diseño:** `medico.cedula_profesional`, `especialidad.nombre`, `diagnostico.codigo`, `consulta.id_cita`, `paciente.correo` y `medico.correo` tienen restricciones `UNIQUE`. Los correos permiten `NULL`; por eso, aunque no se pueden repetir los correos registrados, no se consideran claves candidatas generales en la normalización.

## 6. ¿Qué anomalías evita la normalización?

La normalización reduce la repetición de datos y evita anomalías de inserción, actualización y borrado.

### Punto de partida: una sola tabla

El documento de normalización utiliza una tabla ilustrativa llamada `REGISTRO_ATENCION`, con datos de paciente, médico, especialidades, cita, consulta y diagnósticos en una misma fila. En ella:

- El nombre completo de paciente y médico aparece combinado en una celda.
- `especialidades_medico` y `diagnosticos` guardan listas dentro de una celda.
- Los datos personales se repiten en cada cita.
- Las citas sin consulta dejan columnas clínicas vacías.

### Primera forma normal (1FN)

**Regla:** cada celda contiene un valor atómico, no hay grupos repetidos y cada relación tiene una clave primaria.

En el proyecto se separan nombres y apellidos y se sacan las listas de especialidades y diagnósticos a relaciones propias.

- **Inserción:** ya se puede asociar un diagnóstico mediante una fila de `consulta_diagnostico`, sin concatenarlo en texto.
- **Actualización:** corregir el nombre de un diagnóstico se hace en el catálogo `diagnostico`, no en cada lista de texto donde aparezca.
- **Borrado:** quitar un diagnóstico de una consulta elimina solo su asociación; no borra los demás diagnósticos de esa consulta.

### Segunda forma normal (2FN)

**Regla:** estar en 1FN y que ningún atributo no clave dependa solo de una parte de una clave compuesta.

Las dependencias parciales identificadas están en las dos relaciones asociativas conceptuales:

- En `MEDICO_ESP_1FN`, `id_especialidad → nombre_especialidad, descripcion_especialidad`. Los datos de especialidad pasan a `especialidad`; `medico_especialidad` conserva la pareja de llaves.
- En `CONSULTA_DIAG_1FN`, `id_diagnostico → codigo, nombre_diagnostico, descripcion_diagnostico`. Los datos pasan a `diagnostico`; `consulta_diagnostico` conserva la pareja de llaves.

Esto evita, por ejemplo, que cambiar el nombre de una especialidad o la descripción de un diagnóstico obligue a actualizar muchas filas asociativas.

### Tercera forma normal (3FN)

**Regla:** estar en 2FN y que ningún atributo no clave dependa de otro atributo no clave; se eliminan dependencias transitivas.

Ejemplo: en la tabla de atención inicial, `id_cita → id_paciente → datos_del_paciente`. Los datos personales pasan a `paciente`; `cita` conserva `id_paciente` como FK. Lo mismo se hace con médico, especialidad y consulta.

Esto evita que cambiar el teléfono de un paciente obligue a corregir todas sus citas o que al borrar su única cita se pierdan sus datos personales.

## 7. ¿Por qué las ocho tablas finales cumplen 3FN?

El criterio utilizado en el documento del proyecto es que cada determinante sea una clave primaria o una clave candidata `NOT NULL` y única, sin dependencias transitivas entre atributos no clave.

| Tabla | Dependencia funcional relevante | Justificación de 3FN |
|---|---|---|
| `paciente` | `id_paciente → nombres, apellidos, fecha_nacimiento, telefono, correo, direccion, activo` | Los atributos dependen de la PK. `correo` admite `NULL`, por lo que su `UNIQUE` no lo convierte en clave candidata general. |
| `medico` | `id_medico → datos_del_medico`; `cedula_profesional → id_medico` | La PK y la cédula profesional (`UNIQUE NOT NULL`) son claves candidatas; las especialidades se separan en la relación N:M. |
| `especialidad` | `id_especialidad → nombre, descripcion`; `nombre → id_especialidad` | Tanto el identificador como el nombre único son determinantes clave. |
| `medico_especialidad` | `(id_medico, id_especialidad) → la misma pareja` | No tiene atributos no clave; solo contiene su clave compuesta. |
| `cita` | `id_cita → id_paciente, id_medico, id_especialidad, fechas, motivo, estado` | Guarda los datos propios de la cita y las FK; los datos de paciente, médico y especialidad viven en sus tablas. |
| `consulta` | `id_consulta → id_cita, fecha_hora_consulta, notas, tratamiento`; `id_cita → id_consulta` por `UNIQUE` | `id_cita` también es clave candidata. No se repiten datos del paciente o médico que se obtienen desde `cita`. |
| `diagnostico` | `id_diagnostico → codigo, nombre, descripcion`; `codigo → id_diagnostico` | El código es `UNIQUE NOT NULL`, por lo que también es clave candidata. |
| `consulta_diagnostico` | `(id_consulta, id_diagnostico) → la misma pareja` | No tiene atributos no clave; solo contiene su clave compuesta. |

**Precisión importante:** los correos de paciente y médico son `UNIQUE`, pero admiten `NULL`. MySQL permite varios `NULL` en una columna `UNIQUE`; por eso el correo no se trata como clave candidata en el análisis de dependencias funcionales.

## 8. ¿Qué garantiza cada FK o restricción?

El modelo tiene nueve restricciones FK. Todas usan `ON DELETE RESTRICT`.

| Restricción | Referencia | Qué garantiza | Ejemplo concreto |
|---|---|---|---|
| `fk_medico_especialidad_medico` | `medico_especialidad.id_medico` → `medico.id_medico` | No se puede asociar una especialidad a un médico inexistente. | No se puede crear una adscripción para un `id_medico` que no exista. |
| `fk_medico_especialidad_especialidad` | `medico_especialidad.id_especialidad` → `especialidad.id_especialidad` | La adscripción debe usar una especialidad del catálogo. | No se puede asociar un médico con una especialidad inexistente. |
| `fk_cita_paciente` | `cita.id_paciente` → `paciente.id_paciente` | Toda cita pertenece a un paciente registrado. | No se puede insertar una cita con un paciente inexistente. |
| `fk_cita_medico` | `cita.id_medico` → `medico.id_medico` | Toda cita se asigna a un médico registrado. | No se puede insertar una cita con un médico inexistente. |
| `fk_cita_especialidad` | `cita.id_especialidad` → `especialidad.id_especialidad` | Toda cita usa una especialidad registrada. | No se puede insertar una cita con una especialidad inexistente. |
| `fk_cita_medico_especialidad` | (`cita.id_medico`, `cita.id_especialidad`) → `medico_especialidad` | El médico debe estar adscrito a la especialidad de la cita; no basta con que ambos existan por separado. | Si un médico solo está adscrito a Medicina General, no se le puede registrar una cita de Cardiología. |
| `fk_consulta_cita` | `consulta.id_cita` → `cita.id_cita` | Toda consulta debe pertenecer a una cita existente. | No se puede registrar una consulta con una cita inexistente. |
| `fk_consulta_diagnostico_consulta` | `consulta_diagnostico.id_consulta` → `consulta.id_consulta` | La asociación debe apuntar a una consulta existente. | No se puede asociar un diagnóstico a una consulta inexistente. |
| `fk_consulta_diagnostico_diagnostico` | `consulta_diagnostico.id_diagnostico` → `diagnostico.id_diagnostico` | Solo se pueden asignar diagnósticos del catálogo. | No se puede asociar un código de diagnóstico que no esté registrado. |

### Otras restricciones del DDL

- `uq_paciente_correo`: evita repetir un correo de paciente cuando está registrado.
- `uq_medico_cedula`: evita que dos médicos compartan cédula profesional.
- `uq_medico_correo`: evita repetir un correo de médico cuando está registrado.
- `uq_especialidad_nombre`: evita duplicar nombres de especialidad.
- `uq_diagnostico_codigo`: evita duplicar códigos del catálogo de diagnósticos.
- `uq_consulta_cita`: permite como máximo una consulta por cita.
- `chk_cita_fechas`: garantiza que `fecha_hora_fin > fecha_hora_inicio`.
- `cita.estado`: `ENUM('programada','atendida','cancelada')` limita los estados permitidos y usa `programada` como valor por defecto.
- `trg_cita_before_insert` y `trg_cita_before_update`: impiden traslapes de citas del mismo médico. Las citas canceladas no ocupan horario; una cita que termina justo cuando empieza la siguiente no se considera traslape.

## 9. ¿Qué ocurre al eliminar un registro relacionado?

Las FK utilizan `ON DELETE RESTRICT`; por tanto, MySQL rechaza el borrado físico de una fila que todavía está referenciada.

Ejemplos:

- No se puede borrar un paciente que tenga citas relacionadas.
- No se puede borrar un médico que tenga adscripciones o citas relacionadas.
- No se puede borrar una especialidad que esté asociada con médicos o citas.
- No se puede borrar una cita que ya tenga una consulta.
- No se puede borrar una consulta que tenga asociaciones con diagnósticos.
- No se puede borrar un diagnóstico que ya esté asociado con consultas.

Para conservar el historial de pacientes y médicos, el proyecto utiliza baja lógica: se cambia `activo` a `FALSE` en lugar de eliminar físicamente el registro. `RESTRICT` no borra automáticamente los registros hijos ni permite que se pierda el historial.

## 10. ¿Por qué se creó cada índice?

Los cuatro índices adicionales se justifican con consultas reales. Los valores de `rows` son estimaciones del plan `EXPLAIN` con los datos de prueba del proyecto, no mediciones de tiempo.

| Índice | Columnas | Consulta que apoya | EXPLAIN antes → después | Qué mejora |
|---|---|---|---|---|
| `idx_cita_medico_inicio` | `(id_medico, fecha_hora_inicio)` | Consulta 04: agenda de un médico en una fecha; también ayuda a la 07. | `ref`, 11 filas, con filesort → `range`, 2 filas, sin filesort. | Primero busca por médico y después por el rango de fecha, aprovechando el orden del índice. |
| `idx_cita_paciente_inicio` | `(id_paciente, fecha_hora_inicio)` | Consulta 03: historial de un paciente en un periodo. | `ref`, 6 filas, con filesort → `range`, 4 filas, sin filesort. | Reduce la búsqueda a las citas del paciente en el rango y las obtiene ordenadas por fecha. También cubre la FK `fk_cita_paciente`. |
| `idx_cita_inicio` | `(fecha_hora_inicio)` | Consulta 06 y reportes que filtran solo por periodo. | `index`, 59 filas → `range`, 15 filas. | Permite buscar directamente el rango de fechas; los índices compuestos anteriores empiezan por paciente o médico y no sirven por sí solos para filtrar solo por fecha. |
| `idx_paciente_apellidos` | `(apellido_paterno, apellido_materno, nombres)` | Búsqueda de pacientes por apellido y directorio de la consulta 01. | Búsqueda por `apellido_paterno`: `ALL`, 18 filas → `ref`, 1 fila. | Evita leer toda la tabla para una búsqueda concreta por apellido. |

### Cómo interpretar EXPLAIN

- `type`: tipo de acceso. En el documento se comparan `ALL` (tabla completa), `index` (recorrido del índice), `ref` y `range` (búsqueda por valor o intervalo).
- `key`: índice que MySQL eligió; `NULL` significa que no eligió uno.
- `rows`: cantidad estimada de filas que examinará.
- `Extra`: muestra operaciones adicionales, como `Using filesort`, `Using index condition` o `Using temporary`.

### Índices que ya existían

Las PK y restricciones `UNIQUE` también se respaldan con índices. InnoDB necesita índices para las FK y puede crearlos automáticamente cuando hacen falta. Por eso se revisaron los índices existentes antes de agregar otros.

Dos detalles del proyecto:

- `idx_cita_paciente_inicio` comienza con `id_paciente`, así que también sirve para la FK `fk_cita_paciente`; MySQL elimina el índice simple redundante que había creado para esa FK.
- `fk_cita_medico_especialidad` comienza con `id_medico`, por lo que su índice también puede apoyar la FK simple `fk_cita_medico`. El índice compuesto nuevo de agenda agrega `fecha_hora_inicio`, que es la columna necesaria para el rango de fechas.

## 11. ¿Qué hace el JOIN de una consulta?

`JOIN` combina filas relacionadas de distintas tablas mediante sus llaves. Se usa para mostrar información descriptiva que está separada y normalizada.

Ejemplos de las consultas del proyecto:

- **Consulta 02:** une `medico` con `medico_especialidad` y `especialidad` para mostrar los médicos adscritos a una especialidad.
- **Consulta 03:** une `cita` con `medico` y `especialidad` para mostrar el historial del paciente con el nombre del médico y la especialidad.
- **Consulta 04:** une `cita` con `paciente` y `especialidad` para mostrar la agenda del médico con los datos de cada paciente.
- **Consulta 08:** une `consulta_diagnostico` con `diagnostico` para contar la frecuencia de cada diagnóstico.
- **Consulta 10:** une `cita` con `especialidad` para agrupar las citas por año, mes y especialidad.

### INNER JOIN y LEFT JOIN

- `INNER JOIN` devuelve las filas que tienen coincidencia en ambas tablas. Se usa, por ejemplo, para mostrar la especialidad asociada a una cita.
- `LEFT JOIN` conserva todas las filas de la tabla izquierda aunque no exista coincidencia a la derecha. En la consulta 07 permite encontrar médicos sin citas en el periodo; después se filtra con `c.id_cita IS NULL`.

## 12. ¿Cómo podría optimizarse el sistema?

La optimización se debe justificar con consultas y planes de ejecución reales, no agregando índices sin motivo.

Decisiones y posibles mejoras coherentes con el proyecto:

1. **Medir primero con `EXPLAIN`.** Revisar `type`, `key`, `rows` y `Extra` antes y después de cada cambio.
2. **Elegir el orden de columnas de índices compuestos.** En los índices de agenda e historial se coloca primero la columna filtrada por igualdad (`id_medico` o `id_paciente`) y después `fecha_hora_inicio` para el rango y orden cronológico.
3. **Respetar el prefijo izquierdo.** Un índice `(id_paciente, fecha_hora_inicio)` sirve para buscar por paciente y fecha, pero no es la mejor opción para una búsqueda que filtra únicamente por fecha; por eso existe `idx_cita_inicio`.
4. **Paginación del directorio.** La consulta 01, con solo 18 pacientes y solicitando casi todas las columnas, sigue usando `ALL` y `Using filesort`; MySQL estima que es más barato que recorrer el índice y después recuperar todas las filas. Con más pacientes o una consulta paginada con `LIMIT`, el índice de apellidos podría resultar más útil.
5. **No crear índices de más.** Cada índice ocupa espacio y agrega trabajo a los `INSERT` y `UPDATE`, porque también debe mantenerse. Se conservaron los que apoyan búsquedas identificadas.
6. **Revisar el trigger con el crecimiento de datos.** Su búsqueda usa el médico y el inicio de la cita. El documento de optimización propone que, si el negocio definiera una duración máxima de cita, se podría acotar la búsqueda temporal a ese límite; no se debe asumir una duración máxima que el proyecto no haya definido.

El índice `idx_cita_inicio` reduce las filas estimadas de 59 a 15, pero `Using temporary` y `Using filesort` permanecen en la consulta 06 porque se agrupa por paciente y se ordena por un `COUNT` calculado después de agrupar. No se debe afirmar que ese índice elimina esas operaciones.

## Resumen rápido para repasar antes de la defensa

- **8 tablas:** `paciente`, `medico`, `especialidad`, `medico_especialidad`, `cita`, `consulta`, `diagnostico`, `consulta_diagnostico`.
- **6 relaciones:** tres 1:N, dos N:M y una 1:0..1.
- **2 tablas asociativas:** `medico_especialidad` y `consulta_diagnostico`.
- **PK:** seis simples y dos compuestas.
- **9 FK:** todas usan `ON DELETE RESTRICT`.
- **Estados de cita:** `programada`, `atendida`, `cancelada`.
- **Regla anti-traslape:** triggers `BEFORE INSERT` y `BEFORE UPDATE`; las citas canceladas no ocupan horario.
- **Normalización:** atomicidad en 1FN, sin dependencias parciales en 2FN y sin dependencias transitivas en 3FN.
- **4 índices adicionales:** agenda por médico, historial por paciente, rango de fecha y búsqueda por apellidos.
- **EXPLAIN:** comparar tipo de acceso, índice utilizado y filas estimadas; no confundir filas estimadas con tiempo real.

## Fuentes del propio proyecto

- [`docs/02_diagrama_ER/relaciones_y_reglas.md`](../02_diagrama_ER/relaciones_y_reglas.md)
- [`docs/03_modelo_relacional/modelo_relacional.md`](../03_modelo_relacional/modelo_relacional.md)
- [`docs/04_normalizacion/normalizacion.md`](../04_normalizacion/normalizacion.md)
- [`sql/01_ddl.sql`](../../sql/01_ddl.sql)
- [`sql/03_consultas.sql`](../../sql/03_consultas.sql)
- [`sql/04_indices.sql`](../../sql/04_indices.sql)
- [`docs/05_optimizacion/optimizacion.md`](../05_optimizacion/optimizacion.md)
