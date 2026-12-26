import 'package:flutter/material.dart';
import '../legal/legal_texts.dart';

class LegalScreen extends StatelessWidget {
  final String titulo;
  final List<Seccion> secciones;

  const LegalScreen.privacidad({super.key})
    : titulo = 'Política de privacidad',
      secciones = privacidad;

  const LegalScreen.terminos({super.key})
    : titulo = 'Términos y condiciones',
      secciones = terminos;

  static void open(BuildContext context, LegalScreen screen) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(titulo)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          children: [
            Text(
              'Última actualización: $fechaActualizacion',
              style: theme.textTheme.bodySmall,
            ),
            for (final s in secciones) ...[
              const SizedBox(height: 20),
              Text(
                s.titulo,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(s.cuerpo, style: theme.textTheme.bodyMedium),
            ],
          ],
        ),
      ),
    );
  }
}
