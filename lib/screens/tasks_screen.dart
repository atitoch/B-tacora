import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../utils/date_utils.dart' as du;
import '../widgets/task_tile.dart';

class TasksScreen extends StatelessWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final tasks = provider.tasks;

    return Column(
      children: [
        Expanded(
          child: tasks.isEmpty
              ? Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(32),
                    child: Text(
                      'Sin tareas. Anota lo que quieres lograr.\n'
                      'Las pendientes se mantienen hasta completarlas.',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : ReorderableListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  buildDefaultDragHandles: false,
                  onReorderItem: context.read<AppProvider>().reorderTasks,
                  itemCount: tasks.length,
                  itemBuilder: (ctx, i) => TaskTile(
                    key: ValueKey(tasks[i].id),
                    task: tasks[i],
                    index: i,
                  ),
                ),
        ),
        const _AddTaskBar(),
      ],
    );
  }
}

class _AddTaskBar extends StatefulWidget {
  const _AddTaskBar();

  @override
  State<_AddTaskBar> createState() => _AddTaskBarState();
}

class _AddTaskBarState extends State<_AddTaskBar> {
  final _ctrl = TextEditingController();
  final _focus = FocusNode();
  TimeOfDay? _hora;
  DateTime? _fecha; // null = el día que se está viendo
  // Por defecto las tareas nuevas se mantienen hasta completarse.
  bool _persistente = true;
  // Evita abrir dos selectores con toques seguidos.
  bool _picking = false;

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// Cierra el teclado mientras el selector está abierto y lo devuelve después.
  Future<T?> _pick<T>(Future<T?> Function() open) async {
    if (_picking) return null;
    _picking = true;
    final hadFocus = _focus.hasFocus;
    _focus.unfocus();
    try {
      return await open();
    } finally {
      _picking = false;
      if (hadFocus && mounted) _focus.requestFocus();
    }
  }

  Future<void> _pickTime() async {
    final picked = await _pick(
      () => showTimePicker(
        context: context,
        initialTime: _hora ?? TimeOfDay.now(),
      ),
    );
    if (picked != null && mounted) setState(() => _hora = picked);
  }

  Future<void> _pickDate() async {
    final provider = context.read<AppProvider>();
    final today = provider.today;
    final current = _fecha ?? provider.selectedDate;
    final picked = await _pick(
      () => showDatePicker(
        context: context,
        initialDate: current.isBefore(today) ? today : current,
        firstDate: today,
        lastDate: du.addDays(today, 365),
        helpText: 'Fecha de la tarea',
      ),
    );
    if (picked != null && mounted) setState(() => _fecha = picked);
  }

  String _label(DateTime d, DateTime today) {
    if (du.isSameDay(d, today)) return 'Hoy';
    if (du.isSameDay(d, du.addDays(today, 1))) return 'Mañana';
    return DateFormat('d MMM', 'es').format(d);
  }

  Future<void> _submit() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    final provider = context.read<AppProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final hora = _hora;
    final fecha = _fecha ?? provider.selectedDate;
    _ctrl.clear();
    setState(() {
      _hora = null;
      _fecha = null;
    });
    _focus.requestFocus();
    try {
      await provider.addTask(
        text,
        horaObjetivo: hora,
        persistente: _persistente,
        fecha: fecha,
      );
      final avisos = [
        if (!du.isSameDay(fecha, provider.selectedDate))
          'Tarea agregada para el ${DateFormat('d MMM', 'es').format(fecha)}.',
        if (hora != null &&
            !_persistente &&
            DateTime(
              fecha.year,
              fecha.month,
              fecha.day,
              hora.hour,
              hora.minute,
            ).isBefore(DateTime.now()))
          'Esa hora ya pasó: no habrá recordatorio.',
      ];
      if (avisos.isNotEmpty) {
        messenger.showSnackBar(SnackBar(content: Text(avisos.join(' '))));
      }
    } catch (e) {
      // Devolver lo escrito para no perderlo.
      if (mounted) _ctrl.text = text;
      messenger.showSnackBar(
        SnackBar(content: Text('Error al guardar tarea: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<AppProvider>();
    final fecha = _fecha ?? provider.selectedDate;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        border: Border(
          top: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _ctrl,
                  focusNode: _focus,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    hintText: 'Nueva tarea...',
                    isDense: true,
                  ),
                  onSubmitted: (_) => _submit(),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: _submit,
                tooltip: 'Agregar tarea',
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          // Una sola fila deslizable: con texto grande un Wrap se comía la lista.
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              spacing: 8,
              children: [
                ActionChip(
                  avatar: const Icon(Icons.event, size: 16),
                  label: Text(_label(fecha, provider.today)),
                  tooltip: 'Fecha de la tarea',
                  onPressed: _pickDate,
                ),
                InputChip(
                  avatar: const Icon(Icons.notifications_outlined, size: 16),
                  label: Text(_hora?.format(context) ?? 'Recordatorio'),
                  onPressed: _pickTime,
                  onDeleted: _hora == null
                      ? null
                      : () => setState(() => _hora = null),
                ),
                FilterChip(
                  label: const Text('Hasta completarla'),
                  selected: _persistente,
                  onSelected: (v) => setState(() => _persistente = v),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
