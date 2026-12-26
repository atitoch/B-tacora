import 'package:btacora/utils/date_utils.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() => initializeDateFormatting('es'));
  final hoy = DateTime(2026, 12, 26);

  test('hoy, ayer y mañana', () {
    expect(tituloDelDia(hoy, hoy), 'Hoy');
    expect(tituloDelDia(DateTime(2026, 12, 25), hoy), 'Ayer');
    expect(tituloDelDia(DateTime(2026, 12, 27), hoy), 'Mañana');
  });

  test('otros días: día de la semana con mayúscula', () {
    expect(tituloDelDia(DateTime(2026, 12, 24), hoy), 'Jueves');
    expect(tituloDelDia(DateTime(2027, 1, 4), hoy), 'Lunes');
  });

  test('ignora la hora del día', () {
    expect(tituloDelDia(DateTime(2026, 12, 26, 23, 59), hoy), 'Hoy');
    expect(tituloDelDia(DateTime(2026, 12, 25, 0, 1), hoy), 'Ayer');
  });
}
