import 'package:material_ui/material_ui.dart';

import '../data/equipment_repository.dart';
import '../models/equipo.dart';
import '../theme/labcontrol_theme.dart';
import '../widgets/section_heading.dart';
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
  bool _cambiandoEstado = false;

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

  Future<void> _cambiarEstado(Equipo equipo, String estado) async {
    if (_cambiandoEstado) return;
    setState(() => _cambiandoEstado = true);
    String mensaje;
    try {
      final cambio = await widget.database.cambiarEstado(
        widget.id,
        equipo.estado,
        estado,
      );
      mensaje = cambio
          ? 'Estado actualizado.'
          : 'El equipo cambió. Revisa su estado.';
      if (mounted) _recargar();
    } catch (_) {
      mensaje = 'No se pudo cambiar el estado. Inténtalo de nuevo.';
    }
    if (!mounted) return;
    setState(() => _cambiandoEstado = false);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(mensaje)));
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
                        color: LabColors.navy,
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
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: const Color(0xFFADE3DE),
                                  letterSpacing: 0.8,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                equipo.nombre,
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 12),
                              StatusBadge(estado: equipo.estado),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      const SectionHeading(
                        title: 'Información del equipo',
                        icon: Icons.info_outline_rounded,
                      ),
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
                        onPressed: _cambiandoEstado
                            ? null
                            : () => _editar(equipo),
                        icon: const Icon(Icons.edit_outlined),
                        label: const Text('Editar'),
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: _cambiandoEstado ? null : _eliminar,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: theme.colorScheme.error,
                          minimumSize: const Size(48, 48),
                        ),
                        icon: const Icon(Icons.delete_outline),
                        label: const Text('Eliminar'),
                      ),
                      const SizedBox(height: 24),
                      const SectionHeading(
                        title: 'Operaciones del laboratorio',
                        icon: Icons.swap_horiz_rounded,
                      ),
                      if (equipo.estado == Equipo.disponible) ...[
                        OutlinedButton(
                          onPressed: _cambiandoEstado
                              ? null
                              : () => _cambiarEstado(equipo, Equipo.prestado),
                          child: const Text('Registrar préstamo'),
                        ),
                        OutlinedButton(
                          onPressed: _cambiandoEstado
                              ? null
                              : () => _cambiarEstado(
                                  equipo,
                                  Equipo.mantenimiento,
                                ),
                          child: const Text('Enviar a mantenimiento'),
                        ),
                      ] else
                        OutlinedButton(
                          onPressed: _cambiandoEstado
                              ? null
                              : () => _cambiarEstado(equipo, Equipo.disponible),
                          child: Text(
                            equipo.estado == Equipo.prestado
                                ? 'Registrar devolución'
                                : 'Finalizar mantenimiento',
                          ),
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
        Text(
          etiqueta.toUpperCase(),
          style: Theme.of(context).textTheme.labelMedium
              ?.copyWith(color: LabColors.muted, letterSpacing: 0.8),
        ),
        const SizedBox(height: 4),
        Text(valor, style: Theme.of(context).textTheme.bodyLarge),
      ],
    );
  }
}
