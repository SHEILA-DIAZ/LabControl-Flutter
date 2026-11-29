import 'package:material_ui/material_ui.dart';

import '../theme/labcontrol_theme.dart';

import '../models/equipo.dart';
import 'equipment_icon.dart';
import 'status_badge.dart';

class EquipmentCard extends StatelessWidget {
  const EquipmentCard({
    super.key,
    required this.equipo,
    required this.onDetails,
    required this.onEdit,
    required this.onDelete,
  });

  final Equipo equipo;
  final VoidCallback onDetails;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                EquipmentIcon(categoria: equipo.categoria, size: 50),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        equipo.codigo,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: LabColors.teal,
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(equipo.nombre, style: theme.textTheme.titleLarge),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              equipo.categoria,
              style: theme.textTheme.bodySmall?.copyWith(
                color: LabColors.muted,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(
                  Icons.place_outlined,
                  size: 18,
                  color: LabColors.muted,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    equipo.ubicacion,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: LabColors.muted,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            StatusBadge(estado: equipo.estado),
            const Divider(height: 28),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 6,
              children: [
                TextButton(
                  onPressed: onDetails,
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Ver detalles'),
                      SizedBox(width: 6),
                      Icon(Icons.arrow_forward_rounded, size: 16),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  onPressed: onEdit,
                  tooltip: 'Editar equipo',
                  style: IconButton.styleFrom(
                    backgroundColor: LabColors.indigoSoft,
                    foregroundColor: LabColors.indigo,
                  ),
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  onPressed: onDelete,
                  tooltip: 'Eliminar equipo',
                  icon: const Icon(Icons.delete_outline),
                  color: theme.colorScheme.error,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
