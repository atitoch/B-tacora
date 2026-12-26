import 'dart:io';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart' show Share, XFile;
import '../providers/app_provider.dart';
import '../services/backup_parser.dart';
import '../utils/date_utils.dart' as du;

const _maxBytes = 10 * 1024 * 1024;

/// Escribe el JSON a un archivo temporal y abre el share sheet del SO.
Future<void> exportBackup(BuildContext context) async {
  final provider = context.read<AppProvider>();
  final messenger = ScaffoldMessenger.of(context);
  // iPad exige un punto de origen para el share sheet.
  final size = MediaQuery.of(context).size;
  final origin = Rect.fromLTWH(0, 0, size.width, size.height / 2);

  try {
    final json = await provider.exportJson();
    final dir = await getTemporaryDirectory();
    final fecha = du.dateKey(DateTime.now());
    final file = File('${dir.path}/btacora_backup_$fecha.json');
    await file.writeAsString(json, flush: true);
    await Share.shareXFiles(
      [XFile(file.path, mimeType: 'application/json')],
      subject: 'B-tácora backup $fecha',
      sharePositionOrigin: origin,
    );
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text('Error al exportar: $e')));
  }
}

/// Pide un archivo de respaldo, confirma y reemplaza los datos.
/// Devuelve `true` si se importó.
Future<bool> importBackup(BuildContext context) async {
  final provider = context.read<AppProvider>();
  final messenger = ScaffoldMessenger.of(context);
  void aviso(String texto) =>
      messenger.showSnackBar(SnackBar(content: Text(texto)));

  try {
    final file = await openFile(
      acceptedTypeGroups: const [
        XTypeGroup(
          label: 'Respaldo JSON',
          extensions: ['json'],
          // Algunos gestores de Android no reportan el tipo JSON.
          mimeTypes: [
            'application/json',
            'application/octet-stream',
            'text/plain',
          ],
          uniformTypeIdentifiers: ['public.json'],
        ),
      ],
    );
    if (file == null) return false;
    if (await file.length() > _maxBytes) {
      aviso('El archivo es demasiado grande para ser un respaldo.');
      return false;
    }
    final data = parseBackup(await file.readAsString());
    if (!context.mounted) return false;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reemplazar datos'),
        content: Text(
          'El respaldo tiene ${data.habits.length} hábitos, '
          '${data.tasks.length} tareas y ${data.notes.length} notas.\n\n'
          'Todo lo que hay ahora en la app se borrará y no se puede deshacer. '
          'Si lo quieres conservar, cancela y expórtalo primero.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Reemplazar'),
          ),
        ],
      ),
    );
    if (ok != true) return false;

    await provider.importBackup(data);
    aviso('Datos importados.');
    return true;
  } on FormatException catch (e) {
    aviso(e.message);
  } catch (e) {
    aviso('No se pudo importar. Tus datos no cambiaron. ($e)');
  }
  return false;
}
