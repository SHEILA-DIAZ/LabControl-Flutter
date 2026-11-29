import 'package:material_ui/material_ui.dart';

import '../theme/labcontrol_theme.dart';

class WelcomeCard extends StatelessWidget {
  const WelcomeCard({super.key, required this.onExplore});

  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: LabColors.tealSoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'ORGANIZA · CONSULTA · GESTIONA',
                  style: TextStyle(
                    color: LabColors.teal,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Gestión de Equipos de Laboratorio',
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 10),
            const Text(
              'Consulta y administra los equipos de tu laboratorio en un solo lugar.',
              style: TextStyle(color: LabColors.muted, height: 1.6),
            ),
            const SizedBox(height: 22),
            FilledButton(
              onPressed: onExplore,
              child: const Row(
                children: [
                  Expanded(child: Text('Explorar inventario')),
                  SizedBox(width: 12),
                  Icon(Icons.arrow_forward_rounded, size: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
