import 'package:material_ui/material_ui.dart';
import 'package:sqflite/sqflite.dart';

import '../data/equipment_repository.dart';
import '../data/rest_equipment_repository.dart';
import '../models/equipo.dart';
import '../theme/labcontrol_theme.dart';
import '../widgets/section_heading.dart';

class EquipmentFormScreen extends StatefulWidget {
  const EquipmentFormScreen({super.key, required this.database, this.equipo});

  final EquipmentRepository database;
  final Equipo? equipo;

  @override
  State<EquipmentFormScreen> createState() => _EquipmentFormScreenState();
}

class _EquipmentFormScreenState extends State<EquipmentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codigoKey = GlobalKey<FormFieldState<String>>();
  late final TextEditingController _codigo;
  late final TextEditingController _nombre;
  late final TextEditingController _ubicacion;
  late final TextEditingController _descripcion;
  late String? _categoria;
  late String _estado;
  bool _guardando = false;
  String? _errorCodigo;
  String? _errorGeneral;

  bool get _editando => widget.equipo != null;

  @override
  void initState() {
    super.initState();
    final equipo = widget.equipo;
    _codigo = TextEditingController(text: equipo?.codigo);
    _nombre = TextEditingController(text: equipo?.nombre);
    _ubicacion = TextEditingController(text: equipo?.ubicacion);
    _descripcion = TextEditingController(text: equipo?.descripcion);
    _categoria = equipo?.categoria;
    _estado = equipo?.estado ?? Equipo.disponible;
  }

  @override
  void dispose() {
    _codigo.dispose();
    _nombre.dispose();
    _ubicacion.dispose();
    _descripcion.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (_guardando) return;
    final camposInvalidos = _formKey.currentState!.validateGranularly();
    if (camposInvalidos.isNotEmpty) {
      _mostrarCampo(camposInvalidos.first.context);
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _guardando = true;
      _errorGeneral = null;
    });
    final descripcion = _descripcion.text.trim();
    final equipo = Equipo(
      id: widget.equipo?.id,
      codigo: _codigo.text.trim(),
      nombre: _nombre.text.trim(),
      categoria: _categoria!,
      estado: _estado,
      ubicacion: _ubicacion.text.trim(),
      descripcion: descripcion.isEmpty ? null : descripcion,
    );
    try {
      if (_editando) {
        final filas = await widget.database.actualizarEquipo(equipo);
        if (filas == 0) {
          _mostrarError('El equipo ya no existe en el inventario.');
          return;
        }
      } else {
        await widget.database.insertarEquipo(equipo);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _editando ? 'Equipo actualizado.' : 'Equipo registrado.',
          ),
        ),
      );
      Navigator.of(context).pop();
    } catch (error) {
      if ((error is DatabaseException &&
              error.isUniqueConstraintError('equipos.codigo')) ||
          (error is EquipmentApiException && error.status == 409)) {
        if (!mounted) return;
        setState(() {
          _guardando = false;
          _errorCodigo = 'Ya existe un equipo con este código.';
        });
        _mostrarCampo(_codigoKey.currentContext!);
      } else {
        _mostrarError('No se pudo guardar el equipo. Inténtalo de nuevo.');
      }
    }
  }

  void _mostrarCampo(BuildContext campo) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!campo.mounted) return;
      Scrollable.ensureVisible(
        campo,
        alignment: 0.15,
        duration: const Duration(milliseconds: 220),
      );
    });
  }

  void _mostrarError(String mensaje) {
    if (!mounted) return;
    setState(() {
      _guardando = false;
      _errorGeneral = mensaje;
    });
  }

  TextFormField _campoObligatorio({
    Key? key,
    required TextEditingController controller,
    required String etiqueta,
    required String mensaje,
    String? error,
    ValueChanged<String>? onChanged,
  }) => TextFormField(
    key: key,
    controller: controller,
    enabled: !_guardando,
    decoration: InputDecoration(
      labelText: etiqueta,
      prefixIcon: Icon(switch (etiqueta) {
        'Código' => Icons.qr_code_2_rounded,
        'Nombre' => Icons.devices_other_rounded,
        'Ubicación' => Icons.place_outlined,
        _ => Icons.edit_outlined,
      }),
    ),
    forceErrorText: error,
    textInputAction: TextInputAction.next,
    onChanged: onChanged,
    validator: (valor) =>
        valor == null || valor.trim().isEmpty ? mensaje : null,
  );

  @override
  Widget build(BuildContext context) {
    final categorias = {
      ...Equipo.categoriasSugeridas,
      ?widget.equipo?.categoria,
    };
    return PopScope(
      canPop: !_guardando,
      child: Scaffold(
        backgroundColor: LabColors.background,
        appBar: AppBar(
          title: Text(_editando ? 'Editar equipo' : 'Registrar equipo'),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          gradient: LabColors.headerGradient,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              _editando
                                  ? Icons.edit_note_rounded
                                  : Icons.add_circle_outline_rounded,
                              size: 28,
                              color: const Color(0xFFB2F3E4),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              _editando
                                  ? 'Actualiza sus datos'
                                  : 'Un nuevo equipo, todo en orden',
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(color: Colors.white),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Completa los campos obligatorios. Solo la descripción es opcional.',
                              style: TextStyle(
                                color: Color(0xFFD5E7ED),
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      const SectionHeading(
                        title: 'Identificación',
                        icon: Icons.badge_outlined,
                      ),
                      _campoObligatorio(
                        key: _codigoKey,
                        controller: _codigo,
                        etiqueta: 'Código',
                        mensaje: 'Ingresa el código.',
                        error: _errorCodigo,
                        onChanged: (_) {
                          if (_errorCodigo != null) {
                            setState(() => _errorCodigo = null);
                          }
                        },
                      ),
                      const SizedBox(height: 16),
                      _campoObligatorio(
                        controller: _nombre,
                        etiqueta: 'Nombre',
                        mensaje: 'Ingresa el nombre.',
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        key: const ValueKey('categoria-equipo'),
                        initialValue: _categoria,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Categoría',
                          prefixIcon: Icon(Icons.category_outlined),
                        ),
                        items: [
                          for (final categoria in categorias)
                            DropdownMenuItem(
                              value: categoria,
                              child: Text(categoria),
                            ),
                        ],
                        onChanged: _guardando
                            ? null
                            : (valor) => _categoria = valor,
                        validator: (valor) => categorias.contains(valor)
                            ? null
                            : 'Selecciona una categoría.',
                      ),
                      const SizedBox(height: 16),
                      const SectionHeading(
                        title: 'Estado y ubicación',
                        icon: Icons.place_outlined,
                      ),
                      DropdownButtonFormField<String>(
                        key: const ValueKey('estado-equipo'),
                        initialValue: _estado,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Estado',
                          prefixIcon: Icon(Icons.radio_button_checked_rounded),
                        ),
                        items: [
                          for (final estado in Equipo.estados)
                            DropdownMenuItem(
                              value: estado,
                              child: Text(estado),
                            ),
                        ],
                        onChanged: _guardando
                            ? null
                            : (valor) {
                                if (valor != null) _estado = valor;
                              },
                        validator: (valor) => Equipo.estados.contains(valor)
                            ? null
                            : 'Selecciona un estado válido.',
                      ),
                      const SizedBox(height: 16),
                      _campoObligatorio(
                        controller: _ubicacion,
                        etiqueta: 'Ubicación',
                        mensaje: 'Ingresa la ubicación.',
                      ),
                      const SizedBox(height: 16),
                      const SectionHeading(
                        title: 'Notas adicionales',
                        icon: Icons.notes_rounded,
                      ),
                      TextFormField(
                        controller: _descripcion,
                        enabled: !_guardando,
                        minLines: 3,
                        maxLines: 5,
                        decoration: const InputDecoration(
                          labelText: 'Descripción (opcional)',
                          prefixIcon: Icon(Icons.notes_outlined),
                          alignLabelWithHint: true,
                        ),
                      ),
                      const SizedBox(height: 24),
                      if (_errorGeneral case final error?) ...[
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            error,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      FilledButton.icon(
                        key: const ValueKey('guardar-equipo'),
                        onPressed: _guardando ? null : _guardar,
                        icon: _guardando
                            ? const SizedBox.square(
                                dimension: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.save_outlined),
                        label: Text(
                          _guardando
                              ? 'Guardando…'
                              : _editando
                              ? 'Actualizar equipo'
                              : 'Guardar equipo',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
