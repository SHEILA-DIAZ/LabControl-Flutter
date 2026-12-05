import 'package:material_ui/material_ui.dart';

import '../data/equipment_repository.dart';
import '../models/equipo.dart';
import '../widgets/empty_state.dart';
import '../widgets/equipment_deletion_dialog.dart';
import '../widgets/equipment_icon.dart';
import '../widgets/status_badge.dart';
import 'equipment_form_screen.dart';

class EquipmentDetailScreen extends StatefulWidget {
  const EquipmentDetailScreen({
    super.key,
    required this.database,
    required this.id,
  });

  final EquipmentRepository database;
  final int id;

  @override
  State<EquipmentDetailScreen> createState() => _EquipmentDetailScreenState();
}

class _EquipmentDetailScreenState extends State<EquipmentDetailScreen> {
  late Future<Equipo?> _equipo;

  @override
  void initState() {
    super.initState();
    _equipo = widget.database.obtenerEquipoPorId(widget.id);
  }

  void _recargar() {
    final equipo = widget.database.obtenerEquipoPorId(widget.id);
    setState(() {
      _equipo = equipo;
    });
  }

  Future<void> _editar(Equipo equipo) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) =>
            EquipmentFormScreen(database: widget.database, equipo: equipo),
      ),
    );
    if (mounted) _recargar();
  }

  Future<void> _eliminar() async {
    final eliminado = await confirmarEliminacion(
      context,
      database: widget.database,
      id: widget.id,
    );
    if (mounted && eliminado) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detalle del equipo')),
      body: SafeArea(
        child: FutureBuilder<Equipo?>(
          future: _equipo,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(
                child: CircularProgressIndicator(
                  semanticsLabel: 'Cargando equipo',
                ),
              );
            }
            if (snapshot.hasError) {
              return EmptyState(
                icon: Icons.error_outline,
                title: 'No se pudo cargar el equipo',
                action: OutlinedButton(
                  onPressed: _recargar,
                  child: const Text('Reintentar'),
                ),
              );
            }
            final equipo = snapshot.data;
            if (equipo == null) {
              return EmptyState(
                icon: Icons.inventory_2_outlined,
                title: 'El equipo ya no está en el inventario',
                action: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Volver al inventario'),
                ),
              );
            }

            final theme = Theme.of(context);
            final descripcion = equipo.descripcion?.trim();
            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              EquipmentIcon(
                                categoria: equipo.categoria,
                                size: 64,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                equipo.codigo,
                                style: theme.textTheme.labelLarge,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                equipo.nombre,
                                style: theme.textTheme.headlineSmall,
                              ),
                              const SizedBox(height: 12),
                              StatusBadge(estado: equipo.estado),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _Dato('Categoría', equipo.categoria),
                              const Divider(height: 28),
                              _Dato('Ubicación', equipo.ubicacion),
                              const Divider(height: 28),
                              _Dato(
                                'Descripción',
                                descripcion == null || descripcion.isEmpty
                                    ? 'Sin descripción'
                                    : descripcion,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      FilledButton.icon(
                        onPressed: () => _editar(equipo),
                        icon: const Icon(Icons.edit_outlined),
                        label: const Text('Editar'),
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: _eliminar,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: theme.colorScheme.error,
                          minimumSize: const Size(48, 48),
                        ),
                        icon: const Icon(Icons.delete_outline),
                        label: const Text('Eliminar'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Dato extends StatelessWidget {
  const _Dato(this.etiqueta, this.valor);

  final String etiqueta;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(etiqueta, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 4),
        Text(valor),
      ],
    );
  }
}
