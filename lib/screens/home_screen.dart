import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/app_provider.dart';
import '../utils/date_utils.dart' as du;
import '../widgets/backup_actions.dart';
import '../widgets/habit_form_dialog.dart';
import '../widgets/note_sheet.dart';
import '../widgets/week_strip.dart';
import 'habits_screen.dart';
import 'history_screen.dart';
import 'legal_screen.dart';
import 'tasks_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  final _tabs = const [
    NavigationDestination(icon: Icon(Icons.repeat), label: 'Hábitos'),
    NavigationDestination(icon: Icon(Icons.checklist), label: 'Tareas'),
    NavigationDestination(
      icon: Icon(Icons.calendar_view_week_outlined),
      label: 'Historial',
    ),
  ];

  final _screens = const [HabitsScreen(), TasksScreen(), HistoryScreen()];

  Future<void> _pickDate(BuildContext context) async {
    final provider = context.read<AppProvider>();
    final first = du.addDays(provider.today, -365);
    final last = du.addDays(provider.today, 365);
    var initial = provider.selectedDate;
    if (initial.isBefore(first)) initial = first;
    if (initial.isAfter(last)) initial = last;
    FocusManager.instance.primaryFocus?.unfocus();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: last,
    );
    if (picked != null && context.mounted) {
      await provider.selectDate(picked);
    }
  }

  /// Hoy / Ayer / Mañana, o el día de la semana.
  static String _titulo(DateTime d, DateTime hoy) {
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

  Future<void> _showAddHabitDialog(BuildContext context) async {
    final provider = context.read<AppProvider>();
    final result = await showModalBottomSheet<dynamic>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      enableDrag: false,
      builder: (_) => const HabitFormDialog(),
    );
    if (result != null && context.mounted) {
      await provider.addHabit(result);
      // Un hábito nuevo empieza hoy: en un día pasado no se vería y parecería perdido.
      if (context.mounted && provider.selectedDate.isBefore(provider.today)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Hábito creado. Aparece desde hoy.')),
        );
      }
    }
  }

  /// Configura la anticipación (en minutos) de las notificaciones.
  Future<void> _showNotifSettings(BuildContext context) async {
    final provider = context.read<AppProvider>();
    const opciones = [0, 5, 10, 15, 30, 60];

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModal) {
            final seleccion = provider.anticipacionMinutos;
            final theme = Theme.of(ctx);
            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                24,
                24,
                24,
                24 + MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Notificaciones',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  FutureBuilder<bool>(
                    future: provider.notificacionesActivas(),
                    builder: (_, snap) => snap.data == false
                        ? _AvisoNotificaciones(
                            onActivar: () async {
                              await provider.reintentarNotificaciones();
                              if (ctx.mounted) setModal(() {});
                            },
                          )
                        : const SizedBox.shrink(),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Anticipación: ¿cuántos minutos antes de la hora del '
                    'hábito o tarea quieres el aviso?',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: opciones.map((min) {
                      final selected = seleccion == min;
                      return ChoiceChip(
                        label: Text(min == 0 ? 'A la hora' : '$min min antes'),
                        selected: selected,
                        onSelected: (_) async {
                          await provider.setAnticipacionMinutos(min);
                          if (ctx.mounted) setModal(() {});
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      child: const Text('Listo'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _onMenu(BuildContext context, String v) {
    switch (v) {
      case 'notif':
        _showNotifSettings(context);
      case 'export':
        exportBackup(context);
      case 'import':
        importBackup(context);
      case 'privacy':
        LegalScreen.open(context, const LegalScreen.privacidad());
      case 'terms':
        LegalScreen.open(context, const LegalScreen.terminos());
    }
  }

  static PopupMenuItem<String> _item(
    String value,
    IconData icon,
    String text,
  ) => PopupMenuItem(
    value: value,
    child: ListTile(
      leading: Icon(icon),
      title: Text(text),
      contentPadding: EdgeInsets.zero,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final selected = provider.selectedDate;
    final esHoy = du.isSameDay(selected, provider.today);
    final fecha = DateFormat(
      selected.year == provider.today.year
          ? "EEEE d 'de' MMMM"
          : "d 'de' MMMM y",
      'es',
    ).format(selected);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: InkWell(
          onTap: () => _pickDate(context),
          borderRadius: BorderRadius.circular(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _titulo(selected, provider.today),
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 22,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      fecha,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.expand_more,
                    size: 16,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          if (!esHoy)
            IconButton(
              icon: const Icon(Icons.today),
              tooltip: 'Ir a hoy',
              onPressed: () => provider.selectDate(provider.today),
            ),
          if (!provider.isFuture)
            IconButton(
              icon: Icon(
                provider.dailyNote == null
                    ? Icons.edit_note
                    : Icons.sticky_note_2,
              ),
              tooltip: 'Nota del día',
              onPressed: () => showNoteSheet(context),
            ),
          PopupMenuButton<String>(
            itemBuilder: (ctx) => [
              _item('notif', Icons.notifications_outlined, 'Notificaciones'),
              _item('export', Icons.ios_share_outlined, 'Exportar datos'),
              _item('import', Icons.file_download_outlined, 'Importar datos'),
              const PopupMenuDivider(),
              _item('privacy', Icons.privacy_tip_outlined, 'Privacidad'),
              _item('terms', Icons.description_outlined, 'Términos'),
            ],
            onSelected: (v) => _onMenu(context, v),
          ),
        ],
      ),
      body: Column(
        children: [
          const WeekStrip(),
          // IndexedStack conserva la tarea a medio escribir al cambiar de tab.
          Expanded(
            child: IndexedStack(index: _tab, children: _screens),
          ),
        ],
      ),
      floatingActionButton: _tab == 0
          ? FloatingActionButton.extended(
              onPressed: () => _showAddHabitDialog(context),
              icon: const Icon(Icons.add),
              label: const Text('Hábito'),
              tooltip: 'Nuevo hábito',
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) {
          FocusManager.instance.primaryFocus?.unfocus();
          setState(() => _tab = i);
        },
        destinations: _tabs,
      ),
    );
  }
}

/// Las notificaciones están bloqueadas en el sistema: sin esto los avisos
/// parecen funcionar (se programan) pero nunca se ven.
class _AvisoNotificaciones extends StatelessWidget {
  final VoidCallback onActivar;
  const _AvisoNotificaciones({required this.onActivar});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Las notificaciones están desactivadas, así que no recibirás avisos.',
            style: TextStyle(color: scheme.onTertiaryContainer),
          ),
          const SizedBox(height: 4),
          Text(
            'Si no aparece el permiso al tocar Activar: Ajustes del teléfono → '
            'Apps → B-tácora → Notificaciones.',
            style: TextStyle(fontSize: 12, color: scheme.onTertiaryContainer),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: onActivar,
              child: const Text('Activar'),
            ),
          ),
        ],
      ),
    );
  }
}
