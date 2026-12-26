import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guardas de configuración: R8 corre en release y, sin estas reglas, las
/// notificaciones programadas dejan de funcionar sin ningún error visible.
void main() {
  test('ProGuard conserva Gson/TypeToken y los modelos del plugin', () {
    final r = File('android/app/proguard-rules.pro').readAsStringSync();
    expect(r, contains('com.google.gson.reflect.TypeToken'));
    expect(r, contains('-keepattributes Signature'));
    expect(r, contains('com.dexterous.flutterlocalnotifications.models'));
  });

  test('el build release usa las reglas', () {
    final g = File('android/app/build.gradle.kts').readAsStringSync();
    expect(g, contains('proguard-rules.pro'));
  });

  test('el ícono de notificación no se recorta', () {
    final k = File('android/app/src/main/res/raw/keep.xml').readAsStringSync();
    expect(k, contains('@mipmap/ic_launcher'));
  });

  test('el manifiesto declara permisos y receptores de notificaciones', () {
    final m = File(
      'android/app/src/main/AndroidManifest.xml',
    ).readAsStringSync();
    for (final s in [
      'POST_NOTIFICATIONS',
      'RECEIVE_BOOT_COMPLETED',
      'USE_EXACT_ALARM',
      'ScheduledNotificationReceiver',
      'ScheduledNotificationBootReceiver',
    ]) {
      expect(m, contains(s), reason: 'falta $s');
    }
  });
}
