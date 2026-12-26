import 'package:btacora/services/notification_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

// Sábado 26 dic 2026, 10:00 (weekday 6).
tz.TZDateTime _sabado10() => tz.TZDateTime(tz.local, 2026, 12, 26, 10);

void main() {
  late NotificationService svc;

  setUpAll(() {
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('America/Mexico_City'));
  });
  setUp(() => svc = NotificationService()..anticipacionMinutos = 0);

  test('hoy más tarde: se programa hoy', () {
    final r = svc.nextWeekday(
      _sabado10(),
      6,
      const TimeOfDay(hour: 18, minute: 30),
    );
    expect(r, tz.TZDateTime(tz.local, 2026, 12, 26, 18, 30));
  });

  test('hoy pero la hora ya pasó: salta a la próxima semana', () {
    final r = svc.nextWeekday(
      _sabado10(),
      6,
      const TimeOfDay(hour: 7, minute: 0),
    );
    expect(r, tz.TZDateTime(tz.local, 2027, 1, 2, 7));
  });

  test('otro día de la semana: el siguiente que toque', () {
    final r = svc.nextWeekday(
      _sabado10(),
      DateTime.monday,
      const TimeOfDay(hour: 21, minute: 0),
    );
    expect(r, tz.TZDateTime(tz.local, 2026, 12, 28, 21));
    expect(r.weekday, DateTime.monday);
  });

  test('anticipación resta minutos al evento', () {
    svc.anticipacionMinutos = 15;
    final r = svc.nextWeekday(
      _sabado10(),
      6,
      const TimeOfDay(hour: 18, minute: 30),
    );
    expect(r, tz.TZDateTime(tz.local, 2026, 12, 26, 18, 15));
  });

  test('anticipación que cruza medianoche cae el día anterior', () {
    svc.anticipacionMinutos = 15;
    // Domingo 00:10 con 15 min antes => sábado 23:55.
    final r = svc.nextWeekday(
      _sabado10(),
      DateTime.sunday,
      const TimeOfDay(hour: 0, minute: 10),
    );
    expect(r, tz.TZDateTime(tz.local, 2026, 12, 26, 23, 55));
  });

  test('si la anticipación ya pasó hoy, no programa en el pasado', () {
    svc.anticipacionMinutos = 60;
    // Evento a las 10:30 con 60 min antes = 09:30, ya pasó a las 10:00.
    final r = svc.nextWeekday(
      _sabado10(),
      6,
      const TimeOfDay(hour: 10, minute: 30),
    );
    expect(r.isAfter(_sabado10()), isTrue);
    expect(r, tz.TZDateTime(tz.local, 2027, 1, 2, 9, 30));
  });
}
