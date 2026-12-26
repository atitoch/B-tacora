import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:btacora/widgets/progress_card.dart';

Future<void> _show(
  WidgetTester t,
  int hechos,
  int total, {
  bool futuro = false,
  bool pasado = false,
}) => t.pumpWidget(
  MaterialApp(
    home: ProgressCard(
      hechos: hechos,
      total: total,
      futuro: futuro,
      pasado: pasado,
    ),
  ),
);

void main() {
  testWidgets('sin hábitos no dice "Día completo"', (t) async {
    await _show(t, 0, 0);
    expect(find.text('No hay hábitos para este día.'), findsOneWidget);
  });

  testWidgets('4 de 5 dice "Casi"', (t) async {
    await _show(t, 4, 5);
    expect(find.text('Casi. Te falta poco.'), findsOneWidget);
  });

  testWidgets('día pasado no pide "empezar"', (t) async {
    await _show(t, 0, 3, pasado: true);
    expect(find.text('Ese día no se marcó ninguno.'), findsOneWidget);
    await _show(t, 1, 3, pasado: true);
    expect(find.text('Así quedó ese día.'), findsOneWidget);
  });
}
