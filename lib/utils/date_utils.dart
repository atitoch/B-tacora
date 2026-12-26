import 'package:intl/intl.dart';

/// Formats a DateTime as 'YYYY-MM-DD' for use as a DB/map key.
/// Single source of truth — do not duplicate in individual models/services.
String dateKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// Suma días de calendario. Sumar `Duration` se desfasa con el horario de verano.
DateTime addDays(DateTime d, int days) =>
    DateTime(d.year, d.month, d.day + days);

/// Hoy / Ayer / Mañana, o el día de la semana.
String tituloDelDia(DateTime d, DateTime hoy) {
  final dias = DateTime(
    d.year,
    d.month,
    d.day,
  ).difference(DateTime(hoy.year, hoy.month, hoy.day)).inDays;
  if (dias == 0) return 'Hoy';
  if (dias == -1) return 'Ayer';
  if (dias == 1) return 'Mañana';
  final s = DateFormat('EEEE', 'es').format(d);
  return s[0].toUpperCase() + s.substring(1);
}
