import 'package:btacora/providers/app_provider.dart';
import 'package:btacora/screens/home_screen.dart';
import 'package:btacora/theme/app_theme.dart';
import 'package:btacora/widgets/task_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'support.dart';

void main() {
  useTestDatabase();
  setUpAll(() => initializeDateFormatting('es'));

  Future<void> pumpHome(WidgetTester t) async {
    // Teléfono pequeño: detecta desbordes.
    t.view.physicalSize = const Size(360, 640);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppProvider(),
        child: MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('es'),
          supportedLocales: const [Locale('es')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: const HomeScreen(),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  testWidgets('crear tarea, elegir fecha y hora, editar y cancelar', (t) async {
    await pumpHome(t);
    await t.tap(find.text('Tareas'));
    await t.pumpAndSettle();

    await t.enterText(find.byType(TextField), 'Caminar');
    // Cambiar de tab no debe perder lo escrito.
    await t.tap(find.text('Historial'));
    await t.pumpAndSettle();
    await t.tap(find.text('Tareas'));
    await t.pumpAndSettle();
    expect(find.text('Caminar'), findsOneWidget);

    await t.tap(find.byTooltip('Fecha de la tarea'));
    await t.pumpAndSettle();
    await t.tap(find.text('Cancelar'));
    await t.pumpAndSettle();
    await t.tap(find.text('Recordatorio'));
    await t.pumpAndSettle();
    await t.tap(find.text('Cancelar'));
    await t.pumpAndSettle();

    await t.tap(find.byTooltip('Agregar tarea'));
    await t.pumpAndSettle();
    expect(find.text('Caminar'), findsOneWidget);

    for (final button in ['Cancelar', 'Guardar']) {
      await t.tap(
        find.descendant(
          of: find.byType(TaskTile),
          matching: find.byIcon(Icons.more_vert),
        ),
      );
      await t.pumpAndSettle();
      await t.tap(find.text('Editar'));
      await t.pumpAndSettle();
      await t.tap(find.text(button));
      await t.pumpAndSettle();
    }
    expect(t.takeException(), isNull);
  });

  testWidgets('nota y formulario de hábito se abren y cierran sin errores', (
    t,
  ) async {
    await pumpHome(t);
    await t.tap(find.byTooltip('Nota del día'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), 'ok');
    await t.tap(find.text('Guardar'));
    await t.pumpAndSettle();

    await t.tap(find.byTooltip('Nuevo hábito'));
    await t.pumpAndSettle();
    await t.tap(find.text('Días específicos'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextFormField), 'Leer');
    await t.ensureVisible(find.text('Crear hábito'));
    await t.tap(find.text('Crear hábito'));
    await t.pumpAndSettle();
    expect(find.text('Selecciona al menos un día'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
