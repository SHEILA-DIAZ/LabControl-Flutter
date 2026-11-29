import 'package:material_ui/material_ui.dart';

import '../theme/labcontrol_theme.dart';

import '../models/equipo.dart';
import 'status_badge.dart';

class SummaryCard extends StatelessWidget {
  const SummaryCard({super.key, required this.equipos});

  final List<Equipo> equipos;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cantidades = <String, int>{
      for (final estado in Equipo.estados) estado: 0,
    };
    for (final equipo in equipos) {
      cantidades.update(equipo.estado, (cantidad) => cantidad + 1);
    }
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Equipos registrados',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: LabColors.muted,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${equipos.length}',
                        style: theme.textTheme.displaySmall,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: LabColors.indigoSoft,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.inventory_2_outlined,
                    color: LabColors.indigo,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            for (final estado in Equipo.estados)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: LabColors.background,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        iconoDeEstado(estado),
                        size: 20,
                        color: estado == Equipo.disponible
                            ? LabColors.green
                            : estado == Equipo.prestado
                            ? LabColors.indigo
                            : LabColors.amber,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(estado, style: theme.textTheme.bodyMedium),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '${cantidades[estado]}',
                        style: theme.textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
