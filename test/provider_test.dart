import 'package:btacora/models/habit.dart';
import 'package:btacora/providers/app_provider.dart';
import 'package:btacora/services/backup_parser.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

Habit habit(String nombre) =>
    Habit(nombre: nombre, tipoFrecuencia: FrecuenciaTipo.diario);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  useTestDatabase();

  var now = DateTime(2026, 12, 26, 10);
  setUp(() => now = DateTime(2026, 12, 26, 10));
  AppProvider build() => AppProvider(clock: () => now);

  test('una fecha elegida se conserva al volver a la app', () async {
    final p = build();
    await p.selectDate(DateTime(2026, 12, 20));
    await p.refreshDate();
    expect(p.selectedDate, DateTime(2026, 12, 20));
    now = DateTime(2026, 12, 27, 1);
    await p.refreshDate();
    expect(p.selectedDate, DateTime(2026, 12, 20));
  });

  test('si se veía hoy, avanza con el cambio de día', () async {
    final p = build();
    now = DateTime(2026, 12, 27, 1);
    await p.refreshDate();
    expect(p.selectedDate, DateTime(2026, 12, 27));
  });

  test('tarea para otra fecha no aparece hoy y sí en su día', () async {
    final p = build();
    await p.addTask('cita', fecha: DateTime(2026, 12, 30));
    expect(p.tasks, isEmpty);
    await p.selectDate(DateTime(2026, 12, 30));
    expect(p.tasks.single.nombre, 'cita');
    await p.toggleTask(p.tasks.single);
    expect(p.tasks.single.completada, isFalse, reason: 'aún es futuro');
  });

  test('editar y crear hábitos respeta el orden', () async {
    final p = build();
    await p.addHabit(habit('a'));
    await p.addHabit(habit('b'));
    await p.updateHabit(p.habits[1].copyWith(nombre: 'b2'));
    final json = await p.exportJson();
    expect(parseBackup(json).habits.map((h) => h['orden']), [0, 1]);
  });

  test('exportar e importar restaura los datos', () async {
    final p = build();
    await p.addHabit(habit('leer'));
    await p.toggleHabit(p.habits.single, true);
    await p.addTask('t', horaObjetivo: const TimeOfDay(hour: 8, minute: 5));
    await p.saveDailyNote(p.selectedDate, 'bien', 4);
    final backup = await p.exportJson();

    await p.deleteHabit(p.habits.single.id!);
    await p.deleteTask(p.tasks.single.id!);
    await p.addTask('sobra');
    await p.importBackup(parseBackup(backup));

    expect(p.habits.single.nombre, 'leer');
    expect(p.logDeHoy(p.habits.single.id!)!.completado, isTrue);
    expect(p.tasks.single.nombre, 't');
    expect(p.dailyNote!.nivelEnergia, 4);
  });

  test('un respaldo que falla a medias no borra nada', () async {
    final p = build();
    await p.addTask('original');
    const task = '{"id":1,"nombre":"x","fecha":"2026-12-26","completada":0}';
    final duplicated = parseBackup(
      '{"version":1,"habits":[],"habit_logs":[],'
      '"tasks":[$task,$task],"daily_notes":[]}',
    );
    await expectLater(p.importBackup(duplicated), throwsA(anything));
    await p.selectDate(p.today);
    expect(p.tasks.single.nombre, 'original');
  });

  test('rechaza archivos inválidos', () {
    for (final bad in [
      'hola',
      '[]',
      '{"version":2}',
      '{"version":1,"habits":[{"id":1,"nombre":"x","tipo_frecuencia":9}],'
          '"habit_logs":[],"tasks":[],"daily_notes":[]}',
    ]) {
      expect(() => parseBackup(bad), throwsFormatException, reason: bad);
    }
  });

  test('nota: solo energía se guarda; vaciarla la borra', () async {
    final p = build();
    await p.saveDailyNote(p.selectedDate, '', 3);
    expect(p.dailyNote!.nivelEnergia, 3);
    await p.saveDailyNote(p.selectedDate, '', null);
    expect(p.dailyNote, isNull);
  });
}
