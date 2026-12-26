import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../widgets/habit_tile.dart';
import '../widgets/progress_card.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final habitos = provider.habitsDeLaFecha;

    if (habitos.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            'No hay hábitos para este día.\nCon el botón + creas uno nuevo.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    final hechos = habitos
        .where((h) => provider.logDeHoy(h.id!)?.completado ?? false)
        .length;

    return ReorderableListView.builder(
      padding: const EdgeInsets.only(bottom: 88),
      buildDefaultDragHandles: false,
      onReorderItem: context.read<AppProvider>().reorderHabits,
      header: ProgressCard(
        hechos: hechos,
        total: habitos.length,
        futuro: provider.isFuture,
        pasado: provider.selectedDate.isBefore(provider.today),
      ),
      itemCount: habitos.length,
      itemBuilder: (ctx, i) =>
          HabitTile(key: ValueKey(habitos[i].id), habit: habitos[i], index: i),
    );
  }
}
