import 'package:btacora/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

double contrast(Color a, Color b) {
  final x = a.computeLuminance() + 0.05, y = b.computeLuminance() + 0.05;
  return x > y ? x / y : y / x;
}

void main() {
  for (final theme in [AppTheme.light(), AppTheme.dark()]) {
    test('contraste AA del texto (${theme.brightness.name})', () {
      final c = theme.colorScheme;
      final pairs = {
        'primary': (c.onPrimary, c.primary),
        'primaryContainer': (c.onPrimaryContainer, c.primaryContainer),
        'surface': (c.onSurface, c.surface),
        'variant': (c.onSurfaceVariant, c.surface),
        'variantHigh': (c.onSurfaceVariant, c.surfaceContainerHighest),
        'tertiary': (c.tertiary, c.surfaceContainerLow),
        'error': (c.error, c.surfaceContainerLow),
      };
      pairs.forEach((name, p) {
        expect(contrast(p.$1, p.$2), greaterThanOrEqualTo(4.5), reason: name);
      });
    });
  }
}
