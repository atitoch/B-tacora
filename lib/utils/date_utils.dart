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
