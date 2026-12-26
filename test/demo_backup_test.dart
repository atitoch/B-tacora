import 'package:btacora/demo/demo_backup.dart';
import 'package:btacora/services/backup_parser.dart';
import 'package:btacora/utils/date_utils.dart' as du;
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Los datos demo pasan por el mismo validador que un respaldo real: si el
  // formato del respaldo cambia, esta prueba avisa antes de romper el APK demo.
  for (final hoy in [
    DateTime(2026, 12, 26),
    DateTime(2027, 3, 1), // cruza fin de mes/año al restar días
    DateTime(2028, 2, 29),
  ]) {
    test('el respaldo demo es válido el ${du.dateKey(hoy)}', () {
      final d = parseBackup(demoBackupJson(hoy));
      expect(d.habits, hasLength(6));
      expect(d.tasks, isNotEmpty);
      expect(d.notes, isNotEmpty);
      // Hay historial, pero nada en el futuro.
      final fechas = d.logs.map((l) => l['fecha'] as String);
      expect(fechas, isNotEmpty);
      expect(fechas.every((f) => f.compareTo(du.dateKey(hoy)) <= 0), isTrue);
    });
  }

  test('hoy queda casi todo pendiente', () {
    final hoy = DateTime(2026, 12, 26);
    final d = parseBackup(demoBackupJson(hoy));
    final deHoy = d.logs.where((l) => l['fecha'] == du.dateKey(hoy));
    expect(deHoy, hasLength(1));
  });
}
