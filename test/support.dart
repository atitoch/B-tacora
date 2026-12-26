import 'dart:io';

import 'package:btacora/services/database_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Base SQLite real en un directorio temporal. El factory sin isolate permite
/// usarla dentro de `testWidgets`.
void useTestDatabase() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
  });
  setUp(() async {
    final dir = Directory.systemTemp.createTempSync('btacora_test');
    addTearDown(() => dir.deleteSync(recursive: true));
    await databaseFactory.setDatabasesPath(dir.path);
    await DatabaseService().close();
    // Abrir aquí: la E/S de archivos no avanza dentro de `testWidgets`.
    await DatabaseService().db;
  });
}
