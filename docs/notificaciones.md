# Notificaciones

Implementadas con `flutter_local_notifications` + `timezone`
(`lib/services/notification_service.dart`). Son **locales**: no hay servidor.

## Qué se programa

| Qué | Cuándo | ID |
|---|---|---|
| Hábito con hora | Semanal, por cada día que le toca (`dayOfWeekAndTime`) | `habitId*10 + díaSemana` |
| Tarea con hora, normal | Una sola vez, en su fecha | `1_000_000_000 + taskId` |
| Tarea persistente | Diaria a esa hora; si su fecha es futura suena una vez y pasa a diaria al abrir la app ese día | igual |

La **anticipación** (0–60 min, panel *Notificaciones*) resta minutos al evento.
Si cruza medianoche, el aviso cae el día anterior (`nextWeekday`, con pruebas).

Al abrir la app se cancelan y reprograman todas (`initialize`), y al cambiar
hábitos, tareas, anticipación o importar un respaldo.

## Permisos y modos de alarma

- `POST_NOTIFICATIONS` (Android 13+): se pide al iniciar. Si está bloqueado, el
  panel *Notificaciones* muestra un aviso con **Activar** (pide el permiso y
  reprograma todo). Si el usuario negó dos veces, Android ya no muestra el
  diálogo: Ajustes → Apps → B-tácora → Notificaciones.
- Alarma **exacta** (`USE_EXACT_ALARM` / `SCHEDULE_EXACT_ALARM`). Si Android la
  revocó, se usa **inexacta** (llega con retraso, pero llega) en lugar de fallar.
- `RECEIVE_BOOT_COMPLETED` + receptor del plugin: reprograma tras reiniciar.

> Google Play limita `USE_EXACT_ALARM` a apps de alarma o calendario. Revisar
> antes de publicar.

## Release (R8): por qué existen las reglas de ProGuard

En release, R8 ofusca clases. El plugin guarda sus alarmas con Gson/`TypeToken`;
sin información de tipos genéricos, **las alarmas no se releen** (por ejemplo al
reprogramar tras reiniciar) y no hay error visible. Por eso:

- `android/app/proguard-rules.pro`: conserva `TypeToken`, atributos `Signature`
  y los modelos del plugin. Está conectado en `android/app/build.gradle.kts`.
- `android/app/src/main/res/raw/keep.xml`: evita que el recortador quite
  `@mipmap/ic_launcher`, que se busca por nombre en runtime (sin ícono, el aviso
  falla en silencio).
- `test/release_config_test.dart` falla si alguien quita estas piezas.

Comprobación objetiva tras `flutter build apk --release`: en
`build/app/outputs/mapping/release/mapping.txt`, `TypeToken` y
`...flutterlocalnotifications.models.NotificationDetails` deben mapearse a sí
mismos (`X -> X:`).

## Diagnóstico en un dispositivo

```bash
S="adb -s <serial>"
$S shell dumpsys alarm | grep -A3 com.atitoch.btacora          # alarmas programadas
$S shell dumpsys notification --noredact | grep -A8 "pkg=com.atitoch.btacora"
$S shell cmd statusbar expand-notifications                     # verlas en pantalla
$S shell appops get com.atitoch.btacora SCHEDULE_EXACT_ALARM
```

Una alarma sana muestra `type=RTC_WAKEUP`, la hora esperada y
`exactAllowReason=policy_permission`.

Prueba de extremo a extremo hecha con el APK **release**: tarea con
recordatorio 3 min adelante → alarma exacta registrada → notificación publicada
al segundo 02 (importancia alta, canal `btacora_tareas`, con ícono).

## Límites conocidos

- Un hábito ya cumplido hoy puede sonar igualmente ese día.
- El ahorro de batería agresivo (Samsung, Xiaomi) puede retrasar avisos: quitar
  B-tácora de la optimización de batería.
- La zona horaria se lee al iniciar; si el teléfono cambia de zona con la app
  cerrada, se corrige en el siguiente arranque.
- Si `flutter_timezone` falla se usa UTC: las horas se desplazarían.
- No verificado: supervivencia de las alarmas a un reinicio con el APK release.
