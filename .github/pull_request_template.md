<!--
Título del PR (igual que el commit, porque se fusiona con squash):
  tipo: descripción en imperativo (iss-XX)
Ejemplo:
  feat: crear tablas paciente, medico y especialidad (iss-08)
-->

Closes #

**Desbloquea a:** #

## Qué se hizo

<!-- Entregable o parte del sistema (DDL, trigger, consulta 6, normalización...). -->

## Descripción

<!-- Qué cambia y por qué. Si tomaste una decisión de diseño, explícala. -->

## Cambios

- 

## Cómo probarlo

```bash
mysql -u root -p < sql/01_ddl.sql
# ...
```

## Resultado de pruebas

<!-- Pega la salida o agrega capturas (docs/06_evidencias/). -->

## Criterios de aceptación

<!-- Copiados del issue. -->

- [ ] 

## Checklist

- [ ] Las dependencias del issue ya estaban **fusionadas** en `develop`
- [ ] La rama y los commits siguen el formato de `docs/convenciones.md`
- [ ] Los scripts corren en orden `01 → 05` sobre una base vacía, sin errores
- [ ] Las consultas que toca este PR dan resultados con los datos de prueba
- [ ] Cumple lo que pide el documento de la actividad para este entregable
- [ ] La documentación no contradice el DDL (README, modelo relacional, normalización)
- [ ] Asigné revisor según la tabla de revisión cruzada
