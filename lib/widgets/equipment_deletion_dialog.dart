import 'package:material_ui/material_ui.dart';

import '../data/equipment_repository.dart';

Future<bool> confirmarEliminacion(
  BuildContext context, {
  required EquipmentRepository database,
  required int id,
}) async {
  final filas = await showDialog<int>(
    context: context,
    barrierDismissible: false,
    builder: (_) =>
        _EquipmentDeletionDialog(eliminar: () => database.eliminarEquipo(id)),
  );
  if (filas == null || !context.mounted) return false;

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        filas == 1 ? 'Equipo eliminado.' : 'El equipo ya no existe.',
      ),
    ),
  );
  return true;
}

class _EquipmentDeletionDialog extends StatefulWidget {
  const _EquipmentDeletionDialog({required this.eliminar});

  final Future<int> Function() eliminar;

  @override
  State<_EquipmentDeletionDialog> createState() =>
      _EquipmentDeletionDialogState();
}

class _EquipmentDeletionDialogState extends State<_EquipmentDeletionDialog> {
  bool _eliminando = false;
  bool _error = false;

  Future<void> _eliminar() async {
    if (_eliminando) return;
    setState(() {
      _eliminando = true;
      _error = false;
    });
    try {
      final filas = await widget.eliminar();
      if (mounted) Navigator.of(context).pop(filas);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _eliminando = false;
        _error = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return PopScope(
      canPop: !_eliminando,
      child: AlertDialog(
        scrollable: true,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        icon: Icon(Icons.delete_outline_rounded, color: colors.error, size: 32),
        title: const Text('Eliminar equipo'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '¿Estás seguro de que deseas eliminar este equipo? Esta acción no se puede deshacer.',
            ),
            if (_eliminando) ...[
              const SizedBox(height: 16),
              const LinearProgressIndicator(
                semanticsLabel: 'Eliminando equipo',
              ),
            ],
            if (_error) ...[
              const SizedBox(height: 12),
              Semantics(
                liveRegion: true,
                child: Text(
                  'No se pudo eliminar el equipo. Inténtalo de nuevo.',
                  style: TextStyle(color: colors.error),
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: _eliminando ? null : () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: _eliminando ? null : _eliminar,
            style: FilledButton.styleFrom(
              backgroundColor: colors.error,
              foregroundColor: colors.onError,
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}
