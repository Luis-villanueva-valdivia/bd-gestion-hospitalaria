# Planeación

## Issues

| # | Issue | Responsable | Milestone | Espera a |
|---|---|---|---|---|
| ISS-01 | Convenciones, ramas y tablero | Luis | 1. Preparación | — |
| ISS-02 | Decisiones de diseño | Luis (con todos) | 1. Preparación | — |
| ISS-03 | Instalar MySQL 8 y probar el entorno | Todos | 1. Preparación | — |
| ISS-04 | Análisis de requerimientos | Jose Armando | 2. Diseño | — |
| ISS-05 | Diagrama entidad-relación | Oswaldo | 2. Diseño | ISS-02 |
| ISS-06 | Modelo relacional | Oswaldo (con Luis) | 2. Diseño | ISS-05 |
| ISS-07 | Normalización hasta 3FN | Jose Armando | 2. Diseño | ISS-06 |
| ISS-08 | Script DDL | Luis | 2. Diseño | ISS-06 |
| ISS-09 | Trigger anti-traslape | Luis | 2. Diseño | ISS-08 |
| ISS-10 | Datos de prueba (DML) | Oswaldo | 3. Implementación | ISS-09 |
| ISS-11 | Las 10 consultas obligatorias | Luis | 3. Implementación | ISS-08 |
| ISS-12 | Índices y EXPLAIN | Luis | 3. Implementación | ISS-10, ISS-11 |
| ISS-13 | Script de demostración | Oswaldo | 3. Implementación | ISS-10, ISS-11 |
| ISS-14 | Evidencias de ejecución | Jose Armando | 3. Implementación | ISS-12, ISS-13 |
| ISS-15 | Reporte técnico integrado | Jose Armando | 4. Entrega | ISS-04, ISS-07, ISS-14 |
| ISS-16 | Presentación | Oswaldo y Jose Armando | 4. Entrega | ISS-13 |
| ISS-17 | Guía de defensa | Oswaldo | 4. Entrega | ISS-07, ISS-12 |
| ISS-18 | Prueba desde cero, release y entrega | Luis | 4. Entrega | ISS-15, ISS-16, ISS-17 |

## Diagrama de dependencias

🟩 puede empezar ya · 🟨 espera a otro issue · 🟥 va al final

```mermaid
flowchart LR
    I01["🟩 ISS-01<br/>Convenciones<br/>Luis"]
    I02["🟩 ISS-02<br/>Decisiones de diseño<br/>Luis"]
    I03["🟩 ISS-03<br/>Instalar MySQL<br/>Todos"]
    I04["🟩 ISS-04<br/>Análisis<br/>Jose Armando"]
    I05["🟨 ISS-05<br/>Diagrama ER<br/>Oswaldo"]
    I06["🟨 ISS-06<br/>Modelo relacional<br/>Oswaldo"]
    I07["🟨 ISS-07<br/>Normalización<br/>Jose Armando"]
    I08["🟨 ISS-08<br/>DDL<br/>Luis"]
    I09["🟨 ISS-09<br/>Trigger<br/>Luis"]
    I10["🟨 ISS-10<br/>DML<br/>Oswaldo"]
    I11["🟨 ISS-11<br/>10 consultas<br/>Luis"]
    I12["🟨 ISS-12<br/>Índices + EXPLAIN<br/>Luis"]
    I13["🟨 ISS-13<br/>Demo<br/>Oswaldo"]
    I14["🟨 ISS-14<br/>Evidencias<br/>Jose Armando"]
    I15["🟥 ISS-15<br/>Reporte técnico<br/>Jose Armando"]
    I16["🟥 ISS-16<br/>Presentación<br/>Oswaldo y Jose Armando"]
    I17["🟥 ISS-17<br/>Guía de defensa<br/>Oswaldo"]
    I18["🟥 ISS-18<br/>Entrega<br/>Luis"]

    I02 --> I05 --> I06
    I06 --> I07
    I06 --> I08 --> I09 --> I10
    I08 --> I11
    I10 --> I12
    I11 --> I12
    I10 --> I13
    I11 --> I13
    I12 --> I14
    I13 --> I14
    I04 --> I15
    I07 --> I15
    I14 --> I15
    I13 --> I16
    I07 --> I17
    I12 --> I17
    I15 --> I18
    I16 --> I18
    I17 --> I18

    classDef verde fill:#d4edda,stroke:#28a745,color:#000
    classDef amarillo fill:#fff3cd,stroke:#ffc107,color:#000
    classDef rojo fill:#f8d7da,stroke:#dc3545,color:#000
    class I01,I02,I03,I04 verde
    class I05,I06,I07,I08,I09,I10,I11,I12,I13,I14 amarillo
    class I15,I16,I17,I18 rojo
```

## Por qué cada dependencia

| Issue | Espera a | Por qué |
|---|---|---|
| ISS-05 Diagrama ER | ISS-02 | Los estados de la cita, su duración, la especialidad de la cita y las entidades extra cambian las entidades y atributos. Si el ER se hace antes, se rehace. |
| ISS-06 Modelo relacional | ISS-05 | El modelo relacional es la traducción del ER a tablas: sin entidades y cardinalidades no hay qué traducir. |
| ISS-07 Normalización | ISS-06 | La 1FN, 2FN y 3FN se justifican sobre las tablas y sus dependencias funcionales ya definidas. |
| ISS-08 DDL | ISS-06 | El DDL implementa exactamente el modelo relacional (tablas, PK, FK, restricciones). Si no coinciden, el reporte contradice el diseño físico. |
| ISS-09 Trigger | ISS-08 | El trigger se crea sobre la tabla `cita`, que debe existir con sus columnas de fecha y hora definitivas. |
| ISS-10 DML | ISS-09 | Los datos se cargan con la regla de no traslape activa: así se demuestra que los datos la cumplen y no se cuela un traslape que rompa la demo. |
| ISS-11 Consultas | ISS-08 | Solo necesita la estructura de las tablas para escribirse; se puede trabajar mientras se llenan los datos. Antes de fusionar se corre con el DML si ya está. |
| ISS-12 Índices | ISS-10, ISS-11 | El EXPLAIN de antes y después solo tiene sentido con las consultas reales y con datos cargados. |
| ISS-13 Demo | ISS-10, ISS-11 | La demo registra datos nuevos sobre los de prueba y ejecuta consultas de cada nivel. |
| ISS-14 Evidencias | ISS-12, ISS-13 | Las capturas se toman de los scripts terminados: DDL, trigger, consultas, EXPLAIN y demo. |
| ISS-15 Reporte | ISS-04, ISS-07, ISS-14 | Integra los 9 puntos del entregable 1; necesita el análisis, la normalización y las evidencias finales. |
| ISS-16 Presentación | ISS-13 | La presentación incluye la demostración en MySQL, que tiene que existir para ensayarla. |
| ISS-17 Guía de defensa | ISS-07, ISS-12 | Responde preguntas sobre normalización e índices; necesita esas decisiones ya tomadas. |
| ISS-18 Entrega | ISS-15, ISS-16, ISS-17 | La prueba desde cero, el release `v1.0.0` y la entrega van cuando todo está fusionado. |

## Calendario

| Día | Qué se hace | Milestone |
|---|---|---|
| **Vie 4 dic** | Repo y tablero (ISS-01), instalar MySQL (ISS-03), reunión de decisiones en la noche (ISS-02). Jose Armando arranca el análisis (ISS-04). | 1. Preparación |
| **Sáb 5 dic** | Diagrama ER (ISS-05) y modelo relacional (ISS-06). Análisis (ISS-04). | 2. Diseño |
| **Dom 6 dic** | DDL (ISS-08) y trigger (ISS-09). Normalización (ISS-07). | 2. Diseño |
| **Lun 7 dic** | DML (ISS-10), consultas (ISS-11), índices + EXPLAIN (ISS-12), demo (ISS-13), evidencias (ISS-14). | 3. Implementación |
| **Mar 8 dic** | Reporte (ISS-15), presentación (ISS-16), guía de defensa (ISS-17), prueba desde cero, release y ensayo (ISS-18). **Todo listo.** | 4. Entrega |
| **Mié 9 dic** | **Exposición y entrega.** | — |

### Riesgos

- **El DDL y el trigger caen en fin de semana** y bloquean casi todo el lunes. Si el modelo relacional sale el sábado, conviene adelantar el DDL.
- **El lunes está muy cargado** (DML → índices → evidencias). Por eso las consultas solo esperan al DDL y no al DML.
- **`sql/01_ddl.sql` lo tocan ISS-08 e ISS-09.** El trigger va al final del archivo para no chocar.

## Tablero

| Columna | Significado |
|---|---|
| **Bloqueado** | Espera a que otro issue se fusione en `develop`. Tiene el label `estado:bloqueado`. |
| **Por hacer** | Sus dependencias ya están fusionadas: se puede empezar. |
| **En progreso** | Alguien ya tiene rama y está trabajando. |
| **En revisión** | Tiene PR abierto esperando aprobación. |
| **Hecho** | PR fusionado en `develop` (el issue se cierra solo con `Closes #XX`). |
