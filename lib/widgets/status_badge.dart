import 'package:material_ui/material_ui.dart';

import '../models/equipo.dart';

IconData iconoDeEstado(String estado) => switch (estado) {
  Equipo.disponible => Icons.check_circle_outline,
  Equipo.prestado => Icons.assignment_return_outlined,
  Equipo.mantenimiento => Icons.build_outlined,
  _ => Icons.help_outline,
};

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.estado});

  final String estado;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: estado == Equipo.disponible
            ? colors.primaryContainer
            : colors.surfaceContainerLow,
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(iconoDeEstado(estado), size: 16, color: colors.onSurface),
            const SizedBox(width: 6),
            Flexible(child: Text(estado, style: theme.textTheme.labelLarge)),
          ],
        ),
      ),
    );
  }
}
