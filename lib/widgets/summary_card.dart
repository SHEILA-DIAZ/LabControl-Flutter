import 'package:material_ui/material_ui.dart';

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
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Equipos registrados', style: theme.textTheme.titleMedium),
            Text('${equipos.length}', style: theme.textTheme.displaySmall),
            const Divider(height: 28),
            for (final estado in Equipo.estados)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Icon(
                      iconoDeEstado(estado),
                      size: 20,
                      color: theme.colorScheme.onSurface,
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Text(estado)),
                    const SizedBox(width: 8),
                    Text(
                      '${cantidades[estado]}',
                      style: theme.textTheme.titleMedium,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
