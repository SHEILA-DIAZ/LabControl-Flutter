import 'package:material_ui/material_ui.dart';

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
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                EquipmentIcon(categoria: equipo.categoria),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(equipo.codigo, style: theme.textTheme.labelLarge),
                      const SizedBox(height: 2),
                      Text(equipo.nombre, style: theme.textTheme.titleLarge),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(equipo.categoria),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.place_outlined, size: 18),
                const SizedBox(width: 6),
                Expanded(child: Text(equipo.ubicacion)),
              ],
            ),
            const SizedBox(height: 12),
            StatusBadge(estado: equipo.estado),
            const Divider(height: 20),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 4,
              children: [
                TextButton(
                  onPressed: onDetails,
                  child: const Text('Ver detalles'),
                ),
                IconButton(
                  onPressed: onEdit,
                  tooltip: 'Editar equipo',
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
