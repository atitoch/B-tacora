import 'package:flutter/material.dart';

/// Resumen del día. El mensaje premia volver, no solo la racha perfecta.
class ProgressCard extends StatelessWidget {
  final int hechos;
  final int total;
  final bool futuro;
  final bool pasado;

  const ProgressCard({
    super.key,
    required this.hechos,
    required this.total,
    required this.futuro,
    this.pasado = false,
  });

  String get _mensaje {
    if (futuro) return 'Así se ve ese día. Prepáralo hoy.';
    if (total == 0) return 'No hay hábitos para este día.';
    if (hechos == total) return 'Día completo. La constancia se construye así.';
    if (pasado) {
      return hechos == 0
          ? 'Ese día no se marcó ninguno.'
          : 'Así quedó ese día.';
    }
    if (hechos == 0) return 'Empieza por el más pequeño.';
    if (hechos * 4 >= total * 3) return 'Casi. Te falta poco.';
    return 'Ya empezaste. Un paso más.';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            futuro ? '$total hábitos planeados' : '$hechos de $total hábitos',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: scheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 4),
          Text(_mensaje, style: TextStyle(color: scheme.onPrimaryContainer)),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : hechos / total,
              minHeight: 8,
              backgroundColor: scheme.surfaceContainerLow,
              semanticsLabel: 'Avance del día',
            ),
          ),
        ],
      ),
    );
  }
}
