import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/task.dart';
import '../providers/app_provider.dart';

Color? _priorityColor(Prioridad p) {
  switch (p) {
    case Prioridad.alta:
      return Colors.red[600];
    case Prioridad.media:
      return Colors.orange[500];
    case Prioridad.baja:
      return Colors.blue[400];
    case Prioridad.ninguna:
      return null;
  }
}

String _priorityLabel(Prioridad p) {
  switch (p) {
    case Prioridad.alta:
      return 'Alta';
    case Prioridad.media:
      return 'Media';
    case Prioridad.baja:
      return 'Baja';
    case Prioridad.ninguna:
      return 'Sin prioridad';
  }
}

class TaskTile extends StatelessWidget {
  final Task task;
  final int index;

  const TaskTile({super.key, required this.task, required this.index});

  Future<void> _showEditDialog(BuildContext context) async {
    final provider = context.read<AppProvider>();
    final result = await showDialog<_TaskEdit>(
      context: context,
      builder: (_) => _TaskEditDialog(task: task),
    );
    if (result == null) return;

    final nombreCambiado =
        result.nombre.isNotEmpty && result.nombre != task.nombre;
    final prioridadCambiada = result.prioridad != task.prioridad;
    final persistenteCambiado = result.persistente != task.persistente;
    if (nombreCambiado ||
        prioridadCambiada ||
        result.hora != task.horaObjetivo ||
        persistenteCambiado) {
      await provider.editTask(
        task,
        nombre: nombreCambiado ? result.nombre : null,
        prioridad: prioridadCambiada ? result.prioridad : null,
        hora: result.hora,
        clearHora: result.hora == null,
        persistente: persistenteCambiado ? result.persistente : null,
      );
    }
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final provider = context.read<AppProvider>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar tarea'),
        content: Text('¿Eliminar "${task.nombre}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await provider.deleteTask(task.id!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.read<AppProvider>();
    final theme = Theme.of(context);
    final dotColor = _priorityColor(task.prioridad);
    final dia = context.select<AppProvider, DateTime>((p) => p.selectedDate);
    // Estado visto desde el día seleccionado (una persistente completada más
    // tarde seguía pendiente ese día).
    final completada = task.completadaEn(dia);
    final provider0 = context.read<AppProvider>();
    final futuro = dia.isAfter(provider0.today);
    // En un día futuro, lo arrastrado se cuenta hasta hoy.
    final diasArrastrada = task.diasArrastrada(futuro ? provider0.today : dia);
    final mutedColor = theme.colorScheme.onSurfaceVariant;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      color: completada
          ? theme.colorScheme.primaryContainer.withValues(alpha: 0.4)
          : null,
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.only(left: 8, right: 12),
        onTap: futuro ? null : () => provider.toggleTask(task),
        leading: Checkbox(
          value: completada,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          onChanged: futuro ? null : (_) => provider.toggleTask(task),
        ),
        title: Row(
          children: [
            if (dotColor != null) ...[
              Container(
                width: 8,
                height: 8,
                margin: const EdgeInsets.only(right: 6),
                decoration: BoxDecoration(
                  color: completada
                      ? dotColor.withValues(alpha: 0.4)
                      : dotColor,
                  shape: BoxShape.circle,
                ),
              ),
            ],
            Flexible(
              child: Text(
                task.nombre,
                style: TextStyle(
                  fontWeight: FontWeight.w400,
                  decoration: completada ? TextDecoration.lineThrough : null,
                  color: completada ? theme.colorScheme.onSurfaceVariant : null,
                ),
              ),
            ),
          ],
        ),
        subtitle: (task.horaObjetivo != null || diasArrastrada > 0)
            ? Wrap(
                spacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (task.horaObjetivo != null)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          // Pendiente con hora → hay recordatorio activo;
                          // completada → solo la hora, sin recordatorio.
                          completada
                              ? Icons.access_time
                              : Icons.notifications_active_outlined,
                          size: 13,
                          color: mutedColor,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          task.horaObjetivo!.format(context),
                          style: TextStyle(fontSize: 12, color: mutedColor),
                        ),
                      ],
                    ),
                  if (diasArrastrada > 0)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.event_repeat, size: 13, color: mutedColor),
                        const SizedBox(width: 4),
                        Text(
                          diasArrastrada == 1
                              ? 'Desde ayer'
                              : 'Desde hace $diasArrastrada días',
                          style: TextStyle(fontSize: 12, color: mutedColor),
                        ),
                      ],
                    ),
                ],
              )
            : null,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            PopupMenuButton<String>(
              icon: Icon(
                Icons.more_vert,
                size: 18,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              onSelected: (v) {
                if (v == 'edit') _showEditDialog(context);
                if (v == 'delete') _confirmDelete(context);
              },
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: 'edit',
                  child: ListTile(
                    leading: Icon(Icons.edit_outlined),
                    title: Text('Editar'),
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                  ),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: ListTile(
                    leading: Icon(Icons.delete_outline),
                    title: Text('Eliminar'),
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                  ),
                ),
              ],
            ),
            ReorderableDragStartListener(
              index: index,
              child: Icon(
                Icons.drag_handle,
                size: 20,
                color: theme.colorScheme.outline,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

typedef _TaskEdit = ({
  String nombre,
  Prioridad prioridad,
  TimeOfDay? hora,
  bool persistente,
});

/// El diálogo es dueño de su controlador: se libera cuando termina la animación
/// de cierre, no al devolver el resultado.
class _TaskEditDialog extends StatefulWidget {
  final Task task;

  const _TaskEditDialog({required this.task});

  @override
  State<_TaskEditDialog> createState() => _TaskEditDialogState();
}

class _TaskEditDialogState extends State<_TaskEditDialog> {
  late final _ctrl = TextEditingController(text: widget.task.nombre);
  late Prioridad _prioridad = widget.task.prioridad;
  late TimeOfDay? _hora = widget.task.horaObjetivo;
  late bool _persistente = widget.task.persistente;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _guardar() => Navigator.of(context).pop<_TaskEdit>((
    nombre: _ctrl.text.trim(),
    prioridad: _prioridad,
    hora: _hora,
    persistente: _persistente,
  ));

  Future<void> _pickTime() async {
    FocusScope.of(context).unfocus();
    final picked = await showTimePicker(
      context: context,
      initialTime: _hora ?? TimeOfDay.now(),
    );
    if (picked != null && mounted) setState(() => _hora = picked);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      title: const Text('Editar tarea'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _ctrl,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Nombre'),
              onSubmitted: (_) => _guardar(),
            ),
            const SizedBox(height: 16),
            Text('Prioridad', style: theme.textTheme.labelMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              children: Prioridad.values.map((p) {
                final color = _priorityColor(p);
                return ChoiceChip(
                  label: Text(_priorityLabel(p)),
                  selected: _prioridad == p,
                  avatar: color != null
                      ? CircleAvatar(backgroundColor: color, radius: 6)
                      : null,
                  onSelected: (_) => setState(() => _prioridad = p),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Text('Hora (opcional)', style: theme.textTheme.labelMedium),
            const SizedBox(height: 8),
            Row(
              children: [
                OutlinedButton.icon(
                  icon: const Icon(Icons.access_time, size: 18),
                  label: Text(_hora?.format(context) ?? 'Sin hora'),
                  onPressed: _pickTime,
                ),
                if (_hora != null)
                  IconButton(
                    icon: const Icon(Icons.close, size: 18),
                    tooltip: 'Quitar hora',
                    onPressed: () => setState(() => _hora = null),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Mantener hasta completarla'),
              subtitle: const Text(
                'Aparece cada día siguiente mientras siga pendiente',
              ),
              value: _persistente,
              onChanged: (v) => setState(() => _persistente = v),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _guardar, child: const Text('Guardar')),
      ],
    );
  }
}
