import 'package:flutter/material.dart';

/// Resumen del día. El mensaje premia volver, no solo la racha perfecta.
class ProgressCard extends StatelessWidget {
  final int hechos;
  final int total;
  final bool futuro;

  const ProgressCard({
    super.key,
    required this.hechos,
    required this.total,
    required this.futuro,
  });

  String get _mensaje {
    if (futuro) return 'Así se ve ese día. Prepáralo hoy.';
    if (hechos == total) return 'Día completo. La constancia se construye así.';
    if (hechos == 0) return 'Empieza por el más pequeño.';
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
