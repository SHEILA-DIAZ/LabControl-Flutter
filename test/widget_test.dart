import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:labcontrol/database/database_helper.dart';
import 'package:labcontrol/main.dart';
import 'package:labcontrol/models/equipo.dart';
import 'package:labcontrol/widgets/equipment_card.dart';
import 'package:labcontrol/widgets/summary_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const _laptop = Equipo(
  codigo: 'LAB-001',
  nombre: 'Laptop del aula',
  categoria: 'Laptop',
  ubicacion: 'Laboratorio A',
  descripcion: 'Incluye cargador.',
);

const _proyector = Equipo(
  codigo: 'LAB-002',
  nombre: 'Proyector del aula',
  categoria: 'Proyector',
  estado: Equipo.prestado,
  ubicacion: 'Laboratorio B',
);

final _explorar = find.widgetWithText(FilledButton, 'Explorar inventario');
final _dialogo = find.byType(AlertDialog);

class _DatabaseDePrueba extends DatabaseHelper {
  _DatabaseDePrueba()
    : super(
        factory: databaseFactoryFfiNoIsolate,
        databasePath: inMemoryDatabasePath,
      );

  bool fallarSiguienteLectura = false;
  bool fallarSiguienteEliminacion = false;
  Completer<void>? pausarAlta;

  @override
  Future<int> insertarEquipo(Equipo equipo) async {
    if (pausarAlta case final pausa?) await pausa.future;
    return super.insertarEquipo(equipo);
  }

  @override
  Future<List<Equipo>> obtenerEquipos() async {
    if (fallarSiguienteLectura) {
      fallarSiguienteLectura = false;
      throw StateError('Fallo de lectura para la prueba');
    }
    return super.obtenerEquipos();
  }

  @override
  Future<int> eliminarEquipo(int id) async {
    if (fallarSiguienteEliminacion) {
      fallarSiguienteEliminacion = false;
      throw StateError('Fallo de eliminación para la prueba');
    }
    return super.eliminarEquipo(id);
  }
}

void main() {
  late _DatabaseDePrueba database;

  setUpAll(sqfliteFfiInit);
  void pruebaWidgets(String nombre, Future<void> Function(WidgetTester) caso) {
    testWidgets(nombre, (tester) async {
      // La apertura y las operaciones FFI comparten la zona del widget test.
      database = _DatabaseDePrueba();
      final db = await database.database;
      try {
        await caso(tester);
      } finally {
        await db.close();
      }
    });
  }

  pruebaWidgets('Registra préstamo y devolución desde el detalle', (
    tester,
  ) async {
    final id = await database.insertarEquipo(_laptop);
    await _abrirDetalle(tester, database);

    final prestamo = find.text('Registrar préstamo');
    await tester.ensureVisible(prestamo);
    await tester.tap(prestamo);
    await tester.pumpAndSettle();
    expect((await database.obtenerEquipoPorId(id))!.estado, Equipo.prestado);
    expect(find.text('Enviar a mantenimiento'), findsNothing);

    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    final devolucion = find.text('Registrar devolución');
    await tester.ensureVisible(devolucion);
    await tester.tap(devolucion);
    await tester.pumpAndSettle();
    expect((await database.obtenerEquipoPorId(id))!.estado, Equipo.disponible);
    expect(find.text('Registrar préstamo'), findsOneWidget);
  });

  pruebaWidgets('Muestra la pantalla de bienvenida', (tester) async {
    final tercerEquipo = _laptop.copyWith(
      codigo: 'LAB-003',
      estado: Equipo.mantenimiento,
    );
    await database.insertarEquipo(_laptop);
    await database.insertarEquipo(_proyector);
    await database.insertarEquipo(tercerEquipo);
    await tester.pumpWidget(LabControlApp(database: database));
    await tester.pumpAndSettle();

    expect(find.text('LabControl'), findsOneWidget);
    expect(find.text('Gestión de Equipos de Laboratorio'), findsOneWidget);
    expect(find.byIcon(Icons.devices_rounded), findsOneWidget);
    expect(find.byType(Card), findsNWidgets(2));

    final resumen = find.byType(SummaryCard);
    expect(
      find.descendant(of: resumen, matching: find.text('3')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: resumen, matching: find.text('1')),
      findsNWidgets(3),
    );
    for (final estado in Equipo.estados) {
      expect(
        find.descendant(of: resumen, matching: find.text(estado)),
        findsOneWidget,
      );
    }
    expect(tester.widget<FilledButton>(_explorar).enabled, isTrue);
  });

  pruebaWidgets('Permite llegar al botón en una pantalla compacta', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 480);
    tester.platformDispatcher.textScaleFactorTestValue = 1.8;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(LabControlApp(database: database));
    await tester.ensureVisible(_explorar);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(_explorar.hitTestable(), findsOneWidget);
  });

  pruebaWidgets('Abre el inventario y vuelve al inicio', (tester) async {
    await _abrirInventario(tester, database);
    expect(find.text('Inventario'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(_explorar, findsOneWidget);
  });

  pruebaWidgets('Muestra el inventario vacío cuando SQLite no tiene filas', (
    tester,
  ) async {
    await _abrirInventario(tester, database);

    expect(find.text('El inventario está vacío'), findsOneWidget);
    expect(find.byType(EquipmentCard), findsNothing);
  });

  pruebaWidgets('Lista los equipos de SQLite con sus datos', (tester) async {
    await database.insertarEquipo(_laptop);
    await database.insertarEquipo(_proyector);
    await _abrirInventario(tester, database);

    expect(find.byType(EquipmentCard), findsNWidgets(2));
    final tarjeta = _tarjeta(_laptop.nombre);
    for (final texto in [
      _laptop.codigo,
      _laptop.categoria,
      _laptop.estado,
      _laptop.ubicacion,
    ]) {
      expect(
        find.descendant(of: tarjeta, matching: find.text(texto)),
        findsOneWidget,
      );
    }
  });

  pruebaWidgets('Combina búsqueda por código o nombre con filtro de estado', (
    tester,
  ) async {
    await database.insertarEquipo(_laptop);
    await database.insertarEquipo(_proyector);
    await _abrirInventario(tester, database);
    final buscar = find.byKey(const ValueKey('buscar-equipos'));

    await tester.enterText(buscar, ' lab-002 ');
    await tester.pumpAndSettle();
    expect(_tarjeta(_proyector.nombre), findsOneWidget);
    expect(_tarjeta(_laptop.nombre), findsNothing);

    await tester.enterText(buscar, 'LAPTOP');
    await tester.pumpAndSettle();
    expect(_tarjeta(_laptop.nombre), findsOneWidget);
    await _seleccionar(tester, 'filtrar-estado', Equipo.prestado);
    expect(find.text('Sin coincidencias'), findsOneWidget);

    await tester.enterText(buscar, '');
    await tester.pumpAndSettle();
    expect(_tarjeta(_proyector.nombre), findsOneWidget);
    expect(_tarjeta(_laptop.nombre), findsNothing);
  });

  pruebaWidgets('Valida el formulario y no guarda campos en blanco', (
    tester,
  ) async {
    await _abrirInventario(tester, database);
    await _tocar(tester, find.text('Registrar'));
    await _escribir(tester, 'Código', '   ');
    await _tocar(tester, find.text('Guardar equipo'));

    for (final error in [
      'Ingresa el código.',
      'Ingresa el nombre.',
      'Selecciona una categoría.',
      'Ingresa la ubicación.',
    ]) {
      expect(find.text(error), findsOneWidget);
    }
    expect(await database.obtenerEquipos(), isEmpty);
  });

  pruebaWidgets('El formulario se desplaza con el teclado abierto', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 560);
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _abrirInventario(tester, database);
    await _tocar(tester, find.text('Registrar'));

    await tester.showKeyboard(_campo('Código'));
    tester.view.viewInsets = const FakeViewPadding(bottom: 240);
    await tester.pumpAndSettle();
    final guardar = find.byKey(const ValueKey('guardar-equipo'));
    await tester.ensureVisible(guardar);
    await tester.pumpAndSettle();

    expect(guardar.hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  pruebaWidgets('Registra un equipo y actualiza la lista y el resumen', (
    tester,
  ) async {
    await _abrirInventario(tester, database);
    await _tocar(tester, find.text('Registrar'));
    await _rellenarFormulario(tester, '  LAB-001  ');
    final pausa = database.pausarAlta = Completer<void>();
    final guardar = find.byKey(const ValueKey('guardar-equipo'));
    await tester.ensureVisible(guardar);
    await tester.tap(guardar);
    await tester.tap(guardar);
    await tester.pump();
    expect(tester.widget<FilledButton>(guardar).enabled, isFalse);
    expect(await database.obtenerEquipos(), isEmpty);
    pausa.complete();
    await tester.pumpAndSettle();

    expect(find.text('Equipo registrado.'), findsOneWidget);
    expect(_tarjeta(_laptop.nombre), findsOneWidget);
    final creado = (await database.obtenerEquipos()).single;
    expect(creado.codigo, _laptop.codigo);
    expect(creado.descripcion, isNull);
    expect(creado.estado, Equipo.disponible);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(
      tester.widget<SummaryCard>(find.byType(SummaryCard)).equipos.single.id,
      creado.id,
    );
  });

  pruebaWidgets('Consulta el detalle, edita y conserva el ID en SQLite', (
    tester,
  ) async {
    final id = await database.insertarEquipo(_laptop);
    await _abrirDetalle(tester, database);

    expect(find.text(_laptop.descripcion!), findsOneWidget);
    await _tocar(tester, find.text('Editar'));
    expect(_textoDeCampo(tester, 'Código'), _laptop.codigo);
    expect(_textoDeCampo(tester, 'Nombre'), _laptop.nombre);
    expect(_textoDeCampo(tester, 'Ubicación'), _laptop.ubicacion);
    expect(
      _textoDeCampo(tester, 'Descripción (opcional)'),
      _laptop.descripcion,
    );
    await _escribir(tester, 'Nombre', 'Laptop actualizada');
    await _seleccionar(tester, 'estado-equipo', Equipo.mantenimiento);
    await _tocar(tester, find.text('Actualizar equipo'));

    expect(find.text('Equipo actualizado.'), findsOneWidget);
    expect(find.text('Detalle del equipo'), findsOneWidget);
    expect(find.text('Laptop actualizada'), findsOneWidget);
    expect(find.text(Equipo.mantenimiento), findsOneWidget);
    final actualizado = (await database.obtenerEquipos()).single;
    expect(actualizado.id, id);
    expect(actualizado.nombre, 'Laptop actualizada');
    expect(actualizado.estado, Equipo.mantenimiento);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(_tarjeta('Laptop actualizada'), findsOneWidget);
  });

  pruebaWidgets('Abre directamente la edición desde una tarjeta', (
    tester,
  ) async {
    await database.insertarEquipo(
      _laptop.copyWith(categoria: 'Medición especializada'),
    );
    await _abrirInventario(tester, database);

    await _tocar(tester, find.byTooltip('Editar equipo'));

    expect(find.text('Editar equipo'), findsOneWidget);
    expect(find.text('Medición especializada'), findsOneWidget);
    expect(_textoDeCampo(tester, 'Código'), _laptop.codigo);
  });

  pruebaWidgets('Confirma la baja desde detalle y regresa al inventario', (
    tester,
  ) async {
    final id = await database.insertarEquipo(_laptop);
    await database.insertarEquipo(_proyector);
    await _abrirDetalle(tester, database);
    await _tocar(tester, find.text('Eliminar'));
    expect(
      find.text(
        '¿Estás seguro de que deseas eliminar este equipo? Esta acción no se puede deshacer.',
      ),
      findsOneWidget,
    );
    expect(await database.obtenerEquipoPorId(id), isNotNull);

    await _tocar(
      tester,
      find.descendant(of: _dialogo, matching: find.text('Eliminar')),
    );
    expect(find.text('Equipo eliminado.'), findsOneWidget);
    expect(find.text('Inventario'), findsOneWidget);
    expect(find.text('Detalle del equipo'), findsNothing);
    expect(_tarjeta(_laptop.nombre), findsNothing);
    expect((await database.obtenerEquipos()).single.codigo, _proyector.codigo);
  });

  pruebaWidgets('Cancelar una baja desde el inventario conserva el equipo', (
    tester,
  ) async {
    final id = await database.insertarEquipo(_laptop);
    await _abrirInventario(tester, database);
    await _tocar(tester, find.byTooltip('Eliminar equipo'));
    await _tocar(tester, find.text('Cancelar'));

    expect(_dialogo, findsNothing);
    expect(_tarjeta(_laptop.nombre), findsOneWidget);
    expect((await database.obtenerEquipos()).single.id, id);
  });

  pruebaWidgets('Explica que el registro ya no existe al abrir su detalle', (
    tester,
  ) async {
    final id = await database.insertarEquipo(_laptop);
    await _abrirInventario(tester, database);
    await database.eliminarEquipo(id);

    await _tocar(tester, find.text('Ver detalles'));
    expect(find.text('El equipo ya no está en el inventario'), findsOneWidget);
    await _tocar(tester, find.text('Volver al inventario'));
    expect(find.text('El inventario está vacío'), findsOneWidget);
  });

  pruebaWidgets('Permite reintentar la lectura del inventario', (tester) async {
    await database.insertarEquipo(_laptop);
    await tester.pumpWidget(LabControlApp(database: database));
    await tester.pumpAndSettle();
    database.fallarSiguienteLectura = true;
    await _tocar(tester, _explorar);
    expect(find.text('No se pudo cargar el inventario'), findsOneWidget);

    await _tocar(tester, find.text('Reintentar'));
    expect(_tarjeta(_laptop.nombre), findsOneWidget);
  });

  pruebaWidgets(
    'Muestra un mensaje para un código duplicado y permite corregirlo',
    (tester) async {
      await database.insertarEquipo(_laptop);
      await _abrirInventario(tester, database);
      await _tocar(tester, find.text('Registrar'));
      await _rellenarFormulario(tester, _laptop.codigo);
      await _tocar(tester, find.text('Guardar equipo'));

      expect(find.text('Ya existe un equipo con este código.'), findsOneWidget);
      expect((await database.obtenerEquipos()).length, 1);
      await _escribir(tester, 'Código', 'LAB-003');
      await _tocar(tester, find.text('Guardar equipo'));
      expect(find.text('Equipo registrado.'), findsOneWidget);
      expect((await database.obtenerEquipos()).map((equipo) => equipo.codigo), [
        'LAB-001',
        'LAB-003',
      ]);
    },
  );

  pruebaWidgets('Un fallo durante la baja permite reintentar en el diálogo', (
    tester,
  ) async {
    final id = await database.insertarEquipo(_laptop);
    await _abrirInventario(tester, database);
    database.fallarSiguienteEliminacion = true;
    await _tocar(tester, find.byTooltip('Eliminar equipo'));
    final confirmar = find.descendant(
      of: _dialogo,
      matching: find.text('Eliminar'),
    );
    await _tocar(tester, confirmar);

    expect(
      find.text('No se pudo eliminar el equipo. Inténtalo de nuevo.'),
      findsOneWidget,
    );
    expect(await database.obtenerEquipoPorId(id), isNotNull);
    await _tocar(tester, confirmar);
    expect(find.text('El inventario está vacío'), findsOneWidget);
    expect(await database.obtenerEquipoPorId(id), isNull);
  });
}

Finder _tarjeta(String nombre) => find.widgetWithText(EquipmentCard, nombre);

Finder _campo(String etiqueta) => find.widgetWithText(TextFormField, etiqueta);

String _textoDeCampo(WidgetTester tester, String etiqueta) =>
    tester.widget<TextFormField>(_campo(etiqueta)).controller!.text;

Future<void> _tocar(WidgetTester tester, Finder objetivo) async {
  await tester.ensureVisible(objetivo);
  await tester.tap(objetivo);
  await tester.pumpAndSettle();
}

Future<void> _abrirInventario(
  WidgetTester tester,
  DatabaseHelper database,
) async {
  await tester.pumpWidget(LabControlApp(database: database));
  await tester.pumpAndSettle();
  await _tocar(tester, _explorar);
}

Future<void> _abrirDetalle(WidgetTester tester, DatabaseHelper database) async {
  await _abrirInventario(tester, database);
  await _tocar(
    tester,
    find.descendant(
      of: _tarjeta(_laptop.nombre),
      matching: find.text('Ver detalles'),
    ),
  );
}

Future<void> _escribir(
  WidgetTester tester,
  String etiqueta,
  String texto,
) async {
  final campo = _campo(etiqueta);
  await tester.ensureVisible(campo);
  await tester.enterText(campo, texto);
  await tester.pumpAndSettle();
}

Future<void> _seleccionar(
  WidgetTester tester,
  String campo,
  String opcion,
) async {
  await _tocar(tester, find.byKey(ValueKey(campo)));
  await _tocar(tester, find.text(opcion).last);
}

Future<void> _rellenarFormulario(WidgetTester tester, String codigo) async {
  await _escribir(tester, 'Código', codigo);
  await _escribir(tester, 'Nombre', _laptop.nombre);
  await _seleccionar(tester, 'categoria-equipo', _laptop.categoria);
  await _escribir(tester, 'Ubicación', _laptop.ubicacion);
}
