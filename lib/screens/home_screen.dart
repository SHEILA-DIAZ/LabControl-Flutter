import 'package:material_ui/material_ui.dart';

import '../data/equipment_repository.dart';
import '../models/equipo.dart';
import '../theme/labcontrol_theme.dart';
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
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LabColors.headerGradient,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(32),
                ),
              ),
              child: SafeArea(
                bottom: false,
                minimum: const EdgeInsets.fromLTRB(24, 24, 24, 30),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: _contentWidth),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'ESPACIO DE TRABAJO',
                                style: TextStyle(
                                  color: Color(0xFFADE3DE),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.5,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                HomeScreen.title,
                                style: theme.textTheme.displaySmall?.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Cada equipo, en su lugar.',
                                style: TextStyle(
                                  color: Color(0xFFD5E7ED),
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Container(
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: const Color(0xFF276777),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: const Color(0xFF458594)),
                          ),
                          child: const Icon(
                            Icons.devices_rounded,
                            color: Color(0xFFB2F3E4),
                            size: 30,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SafeArea(
              top: false,
              minimum: const EdgeInsets.fromLTRB(20, 24, 20, 28),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _contentWidth),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      WelcomeCard(onExplore: _abrirInventario),
                      const SizedBox(height: 24),
                      Padding(
                        padding: const EdgeInsets.only(left: 4, bottom: 12),
                        child: Text(
                          'Tu laboratorio de un vistazo',
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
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
