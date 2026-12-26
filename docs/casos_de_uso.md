# Casos de uso

Usuario: una persona que quiere sostener hábitos y volver a ellos cuando falla.
Todo ocurre en su dispositivo, sin cuenta.

| # | Caso de uso | Estado |
|---|-------------|--------|
| 1 | Primer arranque: elegir hora de despertar y cargar hábitos semilla | Cubierto |
| 2 | Primer arranque en un teléfono nuevo: restaurar un respaldo | Cubierto |
| 3 | Crear, editar, reordenar y eliminar hábitos | Cubierto |
| 4 | Marcar el cumplimiento de hoy o de un día pasado | Cubierto |
| 5 | Ver racha, fallos consecutivos y últimos 14 días | Cubierto |
| 6 | Crear una tarea para hoy o una fecha futura, con o sin recordatorio | Cubierto |
| 7 | Arrastrar tareas pendientes hasta completarlas | Cubierto |
| 8 | Escribir, corregir y borrar la nota y energía del día | Cubierto |
| 9 | Configurar la anticipación de los avisos | Cubierto |
| 10 | Exportar e importar (reemplaza todo) | Cubierto |
| 11 | Consultar privacidad y términos | Cubierto |
| 12 | Pausar un hábito sin borrar su historial | **Falta** (el modelo tiene `activo`, no hay interfaz) |
| 13 | Releer notas y ver la evolución de la energía | **Falta** (solo día por día) |
| 14 | Borrar todos los datos desde la app | **Falta** (borrar datos de la app o desinstalar) |

## Límites conocidos

- Solo orientación vertical: en horizontal el encabezado fijo deja una tarjeta
  visible. Quitar el bloqueo cuando el encabezado scrollee con la lista.
- Notificaciones: ver `docs/notificaciones.md` (batería, permisos, zona horaria).
- Un hábito ya cumplido hoy puede sonar igualmente ese día.
- El recordatorio de una tarea persistente futura suena una vez; pasa a ser
  diario cuando la app se abre a partir de su fecha.
- Cambiar los días de un hábito recalcula cómo se ve su historial.
- Importar no combina datos ni restaura la preferencia de anticipación.

## Antes de publicar

- Completar `responsable` y `contacto` en `lib/legal/legal_texts.dart`, revisarlo
  con asesoría legal y alojar los textos en una URL pública.
- Configurar la firma de release de Android (hoy usa la clave de depuración).
- Release usa R8: no quitar `proguard-rules.pro` ni `keep.xml` (ver
  `docs/notificaciones.md`).
- Revisar `USE_EXACT_ALARM`: Google Play lo limita a apps de alarma o calendario.
