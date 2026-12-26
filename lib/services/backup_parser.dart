import 'dart:convert';
import '../utils/date_utils.dart' as du;

/// Contenido ya validado de un archivo de respaldo, listo para insertar.
class BackupData {
  final List<Map<String, Object?>> habits;
  final List<Map<String, Object?>> logs;
  final List<Map<String, Object?>> tasks;
  final List<Map<String, Object?>> notes;

  BackupData({
    required this.habits,
    required this.logs,
    required this.tasks,
    required this.notes,
  });
}

/// Valida un respaldo JSON. Un valor fuera de rango en la BD impediría arrancar
/// la app, así que cualquier fila inválida rechaza el archivo completo.
/// Solo se copian columnas conocidas.
BackupData parseBackup(String source) {
  Object? root;
  try {
    root = jsonDecode(source);
  } on FormatException {
    throw const FormatException('El archivo no es un JSON válido.');
  }
  if (root is! Map || root['version'] != 1) {
    throw const FormatException('No es un respaldo de B-tácora compatible.');
  }

  List<Map<String, Object?>> table(
    String name,
    Map<String, Object?> Function(Map row) convert,
  ) {
    final rows = (root as Map)[name];
    if (rows is! List) {
      throw FormatException('Falta la sección "$name".');
    }
    return [
      for (final r in rows)
        if (r is Map)
          convert(r)
        else
          throw FormatException('Registro inválido en "$name".'),
    ];
  }

  Never bad(String field) =>
      throw FormatException('Valor inválido en el campo "$field".');

  int integer(Map r, String k, {int min = 0, int max = 1 << 40, int? orElse}) {
    final v = r[k] ?? orElse;
    if (v is! int || v < min || v > max) bad(k);
    return v;
  }

  String text(Map r, String k, {bool allowEmpty = false}) {
    final v = r[k];
    if (v is! String || (!allowEmpty && v.trim().isEmpty)) bad(k);
    return v;
  }

  String date(Map r, String k) {
    final v = text(r, k);
    final d = DateTime.tryParse(v);
    if (d == null || du.dateKey(d) != v) bad(k);
    return v;
  }

  String? optionalDate(Map r, String k) => r[k] == null ? null : date(r, k);

  Map<String, Object?> time(Map r) {
    if (r['hora_h'] == null && r['hora_m'] == null) {
      return {'hora_h': null, 'hora_m': null};
    }
    return {
      'hora_h': integer(r, 'hora_h', max: 23),
      'hora_m': integer(r, 'hora_m', max: 59),
    };
  }

  final habits = table('habits', (r) {
    final dias = r['dias_semana'];
    if (dias != null) {
      if (dias is! String) bad('dias_semana');
      if (dias.isNotEmpty &&
          !dias.split(',').every((d) => RegExp(r'^[1-7]$').hasMatch(d))) {
        bad('dias_semana');
      }
    }
    return {
      'id': integer(r, 'id', min: 1),
      'nombre': text(r, 'nombre'),
      'tipo_frecuencia': integer(r, 'tipo_frecuencia', max: 1),
      'dias_semana': dias,
      ...time(r),
      'activo': integer(r, 'activo', max: 1, orElse: 1),
      'fecha_creacion': optionalDate(r, 'fecha_creacion'),
      'orden': integer(r, 'orden', orElse: 0),
    };
  });

  final habitIds = {for (final h in habits) h['id']};

  final logs =
      table('habit_logs', (r) {
          final nota = r['nota'];
          if (nota != null && nota is! String) bad('nota');
          return {
            'habit_id': integer(r, 'habit_id', min: 1),
            'fecha': date(r, 'fecha'),
            'completado': integer(r, 'completado', max: 1),
            'nota': nota,
            ...time(r),
          };
        })
        // Registros huérfanos (de hábitos borrados) no se restauran.
        ..removeWhere((l) => !habitIds.contains(l['habit_id']));

  final tasks = table(
    'tasks',
    (r) => {
      'id': integer(r, 'id', min: 1),
      'nombre': text(r, 'nombre'),
      'fecha': date(r, 'fecha'),
      'completada': integer(r, 'completada', max: 1),
      'prioridad': integer(r, 'prioridad', max: 3, orElse: 0),
      'orden': integer(r, 'orden', orElse: 0),
      ...time(r),
      'persistente': integer(r, 'persistente', max: 1, orElse: 0),
      'fecha_completada': optionalDate(r, 'fecha_completada'),
    },
  );

  final notes = table(
    'daily_notes',
    (r) => {
      'fecha': date(r, 'fecha'),
      'texto': text(r, 'texto', allowEmpty: true),
      'nivel_energia': r['nivel_energia'] == null
          ? null
          : integer(r, 'nivel_energia', min: 1, max: 5),
    },
  );

  return BackupData(habits: habits, logs: logs, tasks: tasks, notes: notes);
}
