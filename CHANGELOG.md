# Changelog

Un apartado por PR fusionado a `main`, del más reciente al más antiguo.

## PR #7 — Documentación y pruebas
- README real, `docs/notificaciones.md` y este changelog.
- Pruebas nuevas: horarios de notificación (`nextWeekday`), respaldo demo,
  título del día, formulario de hábito a 360 dp con texto grande y guardas de
  configuración de release (ProGuard, `keep.xml`, manifiesto).
- `tituloDelDia` pasa a `utils/date_utils.dart`.

## PR #5 — Notificaciones fiables
- Reglas de ProGuard para Gson/`TypeToken` y modelos del plugin (R8 en release).
- `keep.xml` para el ícono de notificación.
- Alarma exacta con fallback a inexacta si Android revocó las exactas.
- El panel *Notificaciones* avisa si el permiso está bloqueado y permite
  reintentar y reprogramar.

## PR #4 — Pulido del flujo de uso
- Progreso: mensaje correcto con 0 hábitos, "Casi" desde 75 % y texto neutro en
  días pasados.
- Título: Ayer / Mañana / día de la semana en lugar de "B-tácora".
- Formulario: "Algunos días" ya no se corta; editar no abre el teclado.
- Tareas: chips en `Wrap`; crear un hábito desde un día pasado avisa.
- Menú y asa de reordenar en el mismo orden en hábitos y tareas.
- Solo vertical (shortcut: el encabezado fijo no deja espacio en horizontal).
- Datos demo con `--dart-define=DEMO_DATA=true`; texto del sistema acotado a 1.3x.

## PR #3 — Importar, legales y rediseño
- Importar respaldos validados con reemplazo atómico; privacidad y términos.
- Fecha por tarea, tira semanal, tarjeta de avance y nueva paleta.
- Correcciones: `TextEditingController` usado tras `dispose`, fecha elegida que
  volvía a hoy, orden de hábitos al editar, selectores en español, rachas con
  horario de verano.

## PR #2 y #1
- Tareas persistentes que se arrastran hasta completarse; `onReorderItem`;
  CI con `flutter analyze` y `flutter test`.
