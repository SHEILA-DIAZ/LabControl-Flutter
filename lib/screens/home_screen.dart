import 'package:material_ui/material_ui.dart';

import '../data/equipment_repository.dart';
import '../models/equipo.dart';
import '../widgets/empty_state.dart';
import '../widgets/summary_card.dart';
import '../widgets/welcome_card.dart';
import 'inventory_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.database});

  static const title = 'LabControl';
  final EquipmentRepository database;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _contentWidth = 528.0;
  late Future<List<Equipo>> _equipos;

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

  Future<void> _abrirInventario() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => InventoryScreen(database: widget.database),
      ),
    );
    if (mounted) _recargar();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: colors.primary,
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(36),
                ),
              ),
              child: SafeArea(
                bottom: false,
                minimum: const EdgeInsets.fromLTRB(24, 28, 24, 36),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: _contentWidth),
                    child: SizedBox(
                      width: double.infinity,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          DecoratedBox(
                            decoration: BoxDecoration(
                              color: colors.primaryContainer,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Icon(
                                Icons.devices_rounded,
                                size: 32,
                                color: colors.onPrimaryContainer,
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            HomeScreen.title,
                            style: theme.textTheme.displaySmall?.copyWith(
                              color: colors.onPrimary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SafeArea(
              top: false,
              minimum: const EdgeInsets.all(24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _contentWidth),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      WelcomeCard(onExplore: _abrirInventario),
                      const SizedBox(height: 16),
                      FutureBuilder<List<Equipo>>(
                        future: _equipos,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState !=
                              ConnectionState.done) {
                            return const Padding(
                              padding: EdgeInsets.all(20),
                              child: Center(
                                child: CircularProgressIndicator(
                                  semanticsLabel: 'Cargando resumen',
                                ),
                              ),
                            );
                          }
                          if (snapshot.hasError) {
                            return EmptyState(
                              icon: Icons.error_outline,
                              title: 'No se pudo cargar el resumen',
                              action: OutlinedButton(
                                onPressed: _recargar,
                                child: const Text('Reintentar'),
                              ),
                            );
                          }
                          return SummaryCard(equipos: snapshot.requireData);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
