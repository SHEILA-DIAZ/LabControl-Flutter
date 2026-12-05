import 'package:material_ui/material_ui.dart';

import '../models/equipo.dart';
import '../theme/labcontrol_theme.dart';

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
    final (foreground, background) = switch (estado) {
      Equipo.disponible => (LabColors.green, LabColors.greenSoft),
      Equipo.prestado => (LabColors.indigo, LabColors.indigoSoft),
      Equipo.mantenimiento => (LabColors.amber, LabColors.amberSoft),
      _ => (LabColors.muted, LabColors.background),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(iconoDeEstado(estado), size: 16, color: foreground),
            const SizedBox(width: 7),
            Flexible(
              child: Text(
                estado,
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(color: foreground),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
