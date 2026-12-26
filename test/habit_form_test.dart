import 'package:btacora/models/habit.dart';
import 'package:btacora/theme/app_theme.dart';
import 'package:btacora/widgets/habit_form_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(WidgetTester t, {Habit? habit}) async {
  // 360 dp con texto grande: si algo se desborda, la prueba falla.
  t.view.physicalSize = const Size(360, 780);
  t.view.devicePixelRatio = 1;
  t.platformDispatcher.textScaleFactorTestValue = 1.3;
  addTearDown(t.view.reset);
  addTearDown(t.platformDispatcher.clearAllTestValues);
  await t.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(body: HabitFormDialog(habit: habit)),
    ),
  );
}

void main() {
  testWidgets('nuevo hábito enfoca el nombre (abre el teclado)', (t) async {
    await _pump(t);
    expect(t.widget<TextField>(find.byType(TextField)).autofocus, isTrue);
  });

  testWidgets('editar no enfoca el nombre (no tapa el botón Guardar)', (
    t,
  ) async {
    await _pump(
      t,
      habit: Habit(
        id: 1,
        nombre: 'Ejercicio',
        tipoFrecuencia: FrecuenciaTipo.diasEspecificos,
        diasSemana: [1, 3],
      ),
    );
    expect(t.widget<TextField>(find.byType(TextField)).autofocus, isFalse);
    expect(find.text('Guardar cambios'), findsOneWidget);
  });

  testWidgets('"Algunos días" cabe en una línea y muestra los días', (t) async {
    await _pump(t);
    await t.tap(find.text('Algunos días'));
    await t.pump();
    expect(find.text('Lun'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
