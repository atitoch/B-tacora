import 'dart:convert';
import '../utils/date_utils.dart' as du;

/// Respaldo de ejemplo con fechas relativas a [hoy]. Solo se usa con
/// `--dart-define=DEMO_DATA=true` para generar APK y capturas de muestra.
String demoBackupJson(DateTime hoy) {
  final base = DateTime(hoy.year, hoy.month, hoy.day);
  String k(int diasAtras) =>
      du.dateKey(DateTime(base.year, base.month, base.day - diasAtras));

  final habits = <Map<String, Object?>>[
    _h(1, 'Hora de pie', 0, null, 6, 30, 0),
    _h(2, 'Inglés', 1, '1,2,3,4', 21, 0, 1),
    _h(3, 'Ejercicio', 1, '1,3,6', 7, 0, 2),
    _h(4, '3 comidas completas', 0, null, null, null, 3),
    _h(5, 'Avanzar proyecto personal', 0, null, null, null, 4),
    _h(6, 'Leer 20 minutos', 0, null, 22, 0, 5),
  ].map((h) => {...h, 'fecha_creacion': k(60)}).toList();

  // Patrones deterministas: cada hábito con su propio ritmo de aciertos.
  bool hit(int id, int d) => switch (id) {
    1 => d % 9 != 4,
    2 => d % 4 != 1,
    3 => d % 3 != 0,
    4 => d % 6 != 5,
    5 => d % 2 == 0 || d < 4,
    _ => d > 7 && d % 5 != 0,
  };
  final logs = <Map<String, Object?>>[];
  for (final h in habits) {
    final id = h['id'] as int;
    final dias = (h['dias_semana'] as String?)?.split(',').map(int.parse);
    for (var d = 0; d < 45; d++) {
      final f = DateTime(base.year, base.month, base.day - d);
      if (dias != null && !dias.contains(f.weekday)) continue;
      if (d == 0 && id != 1) continue; // hoy queda casi todo pendiente
      logs.add({
        'habit_id': id,
        'fecha': k(d),
        'completado': hit(id, d) ? 1 : 0,
        'nota': null,
        'hora_h': null,
        'hora_m': null,
      });
    }
  }

  final tasks = <Map<String, Object?>>[
    _t(1, 'Pagar la renta', 0, 0, 1, 10, 0),
    _t(2, 'Llamar al dentista', 3, 0, 1, null, null, comp: false),
    _t(3, 'Preparar presentación del lunes', 0, 0, 1, 16, 30),
    _t(4, 'Comprar proteína', 0, 0, 0, null, null),
    _t(5, 'Renovar seguro del auto', -4, 0, 1, 9, 0),
    _t(6, 'Enviar factura a cliente', 2, 1, 0, null, null, comp: true),
    _t(7, 'Reservar vuelo', 1, 0, 1, null, null, comp: true),
  ].map((t) => {...t, 'fecha': k(t['fecha'] as int)}).toList();
  for (final t in tasks) {
    if (t['completada'] == 1) t['fecha_completada'] = t['fecha'];
  }

  final notas = [
    (0, 'Buen arranque: salí a caminar antes de trabajar.', 4),
    (1, 'Día pesado, pero cumplí lo esencial.', 3),
    (2, 'Poco sueño, bajé el ritmo.', 2),
    (4, 'Terminé el módulo de importación. Me sentí enfocado.', 5),
    (6, 'Descanso. Cocinar con calma.', 4),
  ];

  return jsonEncode({
    'version': 1,
    'exported_at': base.toIso8601String(),
    'habits': habits,
    'habit_logs': logs,
    'tasks': tasks,
    'daily_notes': [
      for (final n in notas)
        {'fecha': k(n.$1), 'texto': n.$2, 'nivel_energia': n.$3},
    ],
  });
}

Map<String, Object?> _h(
  int id,
  String n,
  int tipo,
  String? dias,
  int? hh,
  int? mm,
  int orden,
) => {
  'id': id,
  'nombre': n,
  'tipo_frecuencia': tipo,
  'dias_semana': dias,
  'hora_h': hh,
  'hora_m': mm,
  'activo': 1,
  'orden': orden,
};

// [fecha] son días hacia atrás (negativo = futuro); persistente=1 se arrastra.
Map<String, Object?> _t(
  int id,
  String n,
  int fecha,
  int prio,
  int pers,
  int? hh,
  int? mm, {
  bool comp = false,
}) => {
  'id': id,
  'nombre': n,
  'fecha': fecha,
  'completada': comp ? 1 : 0,
  'prioridad': prio,
  'orden': id,
  'hora_h': hh,
  'hora_m': mm,
  'persistente': pers,
  'fecha_completada': null,
};
