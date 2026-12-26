# B-tácora

Seguimiento de hábitos y tareas en el teléfono, sin cuenta y sin conexión.
*Caer es parte. Volver es el hábito.* Todo se guarda en el dispositivo (SQLite);
se puede exportar e importar un respaldo JSON.

Flutter · Android e iOS · tema claro/oscuro · español.

## Desarrollo

```bash
flutter pub get
flutter run                 # en un dispositivo o emulador
flutter analyze --no-fatal-infos
flutter test                # ~38 pruebas, incluida SQLite real (sqflite_common_ffi)
```

CI (`.github/workflows/flutter.yml`) corre análisis y pruebas en cada PR.

### Datos de muestra (APK demo, capturas)

```bash
flutter build apk --release --dart-define=DEMO_DATA=true
```

En el **primer arranque** carga 6 hábitos con 45 días de historial, 7 tareas y
5 notas, con fechas relativas a hoy (`lib/demo/demo_backup.dart`). Pasa por el
mismo validador que un respaldo real. Sin el flag la app se comporta normal.
Las capturas de ejemplo están en `docs/screenshots/`.

### Probar en un dispositivo con `adb`

```bash
adb devices -l
adb -s <serial> install -r build/app/outputs/flutter-apk/app-release.apk
adb -s <serial> shell dumpsys window | grep mCurrentFocus   # ¿qué app está al frente?
adb -s <serial> exec-out screencap -p > captura.png
```

Verifica siempre la app en primer plano antes de tocar: la tecla *atrás* en la
raíz cierra la app y deja ver la anterior. Si cambias `wm size`/`wm density`,
restaura con `wm size reset` y `wm density reset`.

## Estructura

| Carpeta | Contenido |
|---|---|
| `lib/models` | Hábito, registro, tarea, nota |
| `lib/providers` | `AppProvider`: estado y reglas (fecha elegida, "hoy", importar) |
| `lib/services` | SQLite, respaldo, rachas, **notificaciones** |
| `lib/screens`, `lib/widgets` | Interfaz |
| `lib/theme` | Paleta y tema (contraste AA verificado en pruebas) |
| `lib/demo` | Datos de muestra |
| `docs/` | Casos de uso, notificaciones, capturas |

## Más documentación

- [`docs/casos_de_uso.md`](docs/casos_de_uso.md): qué cubre la app y qué falta.
- [`docs/notificaciones.md`](docs/notificaciones.md): cómo funcionan, release/R8 y diagnóstico.
- [`CHANGELOG.md`](CHANGELOG.md): cambios por PR.

## Antes de publicar

Ver el final de `docs/casos_de_uso.md` (firma de release, datos legales, permiso
de alarmas exactas).
