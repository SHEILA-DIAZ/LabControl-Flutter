import 'package:material_ui/material_ui.dart';

import '../data/equipment_repository.dart';
import '../models/equipo.dart';
import '../theme/labcontrol_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/equipment_card.dart';
import '../widgets/equipment_deletion_dialog.dart';
import 'equipment_detail_screen.dart';
import 'equipment_form_screen.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key, required this.database});

  final EquipmentRepository database;

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  static const _todos = 'Todos';
  late Future<List<Equipo>> _equipos;
  String _busqueda = '';
  String _estado = _todos;

  @override
  void initState() {
    super.initState();
    _equipos = widget.database.obtenerEquipos();
  }

  void _recargar() {
    final equipos = widget.database.obtenerEquipos();
    setState(() {
      _equipos = equipos;
    });
  }

  Future<void> _abrir(Widget pantalla) async {
    FocusScope.of(context).unfocus();
    await Navigator.of(context)
        .push<void>(MaterialPageRoute(builder: (_) => pantalla));
    if (mounted) _recargar();
  }

  Future<void> _eliminar(int id) async {
    FocusScope.of(context).unfocus();
    final actualizar = await confirmarEliminacion(
      context,
      database: widget.database,
      id: id,
    );
    if (mounted && actualizar) _recargar();
  }

  Widget _contenido(AsyncSnapshot<List<Equipo>> snapshot) {
    if (snapshot.connectionState != ConnectionState.done) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: CircularProgressIndicator(
            semanticsLabel: 'Cargando inventario',
          ),
        ),
      );
    }
    if (snapshot.hasError) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: EmptyState(
          icon: Icons.error_outline,
          title: 'No se pudo cargar el inventario',
          action: OutlinedButton(
            onPressed: _recargar,
            child: const Text('Reintentar'),
          ),
        ),
      );
    }

    final equipos = snapshot.requireData;
    if (equipos.isEmpty) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: EmptyState(
          icon: Icons.inventory_2_outlined,
          title: 'El inventario está vacío',
          message: 'Pulsa Registrar para agregar el primer equipo.',
        ),
      );
    }
    final visibles = equipos.where((equipo) {
      return (_estado == _todos || equipo.estado == _estado) &&
          (equipo.codigo.toLowerCase().contains(_busqueda) ||
              equipo.nombre.toLowerCase().contains(_busqueda));
    }).toList();
    if (visibles.isEmpty) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: EmptyState(
          icon: Icons.search_off_outlined,
          title: 'Sin coincidencias',
          message: 'Cambia la búsqueda o el filtro de estado.',
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
      sliver: SliverList.separated(
        itemCount: visibles.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final equipo = visibles[index];
          final id = equipo.id!;
          return EquipmentCard(
            key: ValueKey(id),
            equipo: equipo,
            onDetails: () => _abrir(
              EquipmentDetailScreen(database: widget.database, id: id),
            ),
            onEdit: () => _abrir(
              EquipmentFormScreen(database: widget.database, equipo: equipo),
            ),
            onDelete: () => _eliminar(id),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Inventario')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: FutureBuilder<List<Equipo>>(
              future: _equipos,
              builder: (context, snapshot) => CustomScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Encuentra el equipo que necesitas',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Consulta, filtra y administra tu inventario.',
                              style: TextStyle(color: LabColors.muted),
                            ),
                          ),
                          const SizedBox(height: 20),
                          TextField(
                            key: const ValueKey('buscar-equipos'),
                            textInputAction: TextInputAction.search,
                            decoration: const InputDecoration(
                              labelText: 'Buscar por código o nombre',
                              prefixIcon: Icon(Icons.search_rounded),
                            ),
                            onChanged: (texto) => setState(
                              () => _busqueda = texto.trim().toLowerCase(),
                            ),
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            key: const ValueKey('filtrar-estado'),
                            initialValue: _estado,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Filtrar por estado',
                              prefixIcon: Icon(Icons.filter_list),
                            ),
                            items: [
                              for (final estado in [_todos, ...Equipo.estados])
                                DropdownMenuItem(
                                  value: estado,
                                  child: Text(estado),
                                ),
                            ],
                            onChanged: (estado) =>
                                setState(() => _estado = estado ?? _todos),
                          ),
                        ],
                      ),
                    ),
                  ),
                  _contenido(snapshot),
                ],
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: MediaQuery.viewInsetsOf(context).bottom > 0
          ? null
          : FloatingActionButton.extended(
              onPressed: () =>
                  _abrir(EquipmentFormScreen(database: widget.database)),
              icon: const Icon(Icons.add),
              label: const Text('Registrar'),
            ),
    );
  }
}
