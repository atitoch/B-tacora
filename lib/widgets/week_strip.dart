import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../utils/date_utils.dart' as du;

/// Semana del día seleccionado: cambiar de fecha con un toque.
class WeekStrip extends StatelessWidget {
  const WeekStrip({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final selected = provider.selectedDate;
    final monday = du.addDays(selected, 1 - selected.weekday);
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: Row(
        children: List.generate(7, (i) {
          final day = du.addDays(monday, i);
          final isSelected = du.isSameDay(day, selected);
          final isToday = du.isSameDay(day, provider.today);
          final fg = isSelected ? scheme.onPrimary : scheme.onSurface;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Semantics(
                button: true,
                selected: isSelected,
                label: DateFormat('EEEE d MMMM', 'es').format(day),
                excludeSemantics: true,
                child: Material(
                  color: isSelected ? scheme.primary : Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(
                      color: isToday ? scheme.primary : scheme.outlineVariant,
                      width: isToday ? 1.5 : 1,
                    ),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => provider.selectDate(day),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Column(
                        children: [
                          Text(
                            DateFormat('EEEEE', 'es').format(day).toUpperCase(),
                            style: TextStyle(fontSize: 11, color: fg),
                          ),
                          Text(
                            '${day.day}',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: fg,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
