import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';

Future<void> showNoteSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    // Un gesto de arrastre no debe descartar lo escrito.
    enableDrag: false,
    builder: (_) => const _NoteSheet(),
  );
}

class _NoteSheet extends StatefulWidget {
  const _NoteSheet();

  @override
  State<_NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends State<_NoteSheet> {
  late final AppProvider _provider;
  // La fecha se fija al abrir: la nota no cambia de día si pasa la medianoche.
  late final DateTime _fecha;
  late final TextEditingController _ctrl;
  int? _energia;

  @override
  void initState() {
    super.initState();
    _provider = context.read<AppProvider>();
    _fecha = _provider.selectedDate;
    _ctrl = TextEditingController(text: _provider.dailyNote?.texto ?? '');
    _energia = _provider.dailyNote?.nivelEnergia;
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    await _provider.saveDailyNote(_fecha, _ctrl.text.trim(), _energia);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        24,
        16,
        24,
        24 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Nota del ${DateFormat('d MMM', 'es').format(_fecha)}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                tooltip: 'Cerrar',
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _ctrl,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              hintText: '¿Cómo fue el día? ¿Qué bloqueó? ¿Qué funcionó?',
            ),
          ),
          const SizedBox(height: 16),
          Text('Energía', style: theme.textTheme.labelMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (var i = 1; i <= 5; i++)
                ChoiceChip(
                  label: Text('$i'),
                  selected: _energia == i,
                  onSelected: (on) => setState(() => _energia = on ? i : null),
                ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _guardar,
              child: const Text('Guardar'),
            ),
          ),
        ],
      ),
    );
  }
}
