import 'package:flutter_test/flutter_test.dart';
import 'package:labcontrol/database/database_helper.dart';
import 'package:labcontrol/models/equipo.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  const tabla = DatabaseHelper.tablaEquipos;
  const equipo = Equipo(
    codigo: 'EQ-001',
    nombre: 'Proyector de laboratorio',
    categoria: 'Proyector',
    ubicacion: 'Laboratorio 1',
  );

  late Future<Database> primeraApertura;
  late Future<Database> segundaApertura;
  late Database db;

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    final helper = DatabaseHelper(
      factory: databaseFactoryFfi,
      databasePath: inMemoryDatabasePath,
    );
    primeraApertura = helper.database;
    segundaApertura = helper.database;
    db = await primeraApertura;
    addTearDown(db.close);
  });

  test('crea la tabla equipos en la versión 1 y genera los IDs', () async {
    final primerId = await db.insert(tabla, equipo.toMap());
    final segundoId = await db.insert(
      tabla,
      equipo.copyWith(codigo: 'EQ-002', descripcion: '').toMap(),
    );
    final filas = await db.query(tabla, orderBy: 'id');

    expect(await db.getVersion(), 1);
    expect(primerId, 1);
    expect(segundoId, 2);
    expect(Equipo.fromMap(filas[0]).toMap(), {
      ...equipo.toMap(),
      'id': primerId,
    });
    expect(Equipo.fromMap(filas[1]).descripcion, '');

    await db.delete(tabla, where: 'id = ?', whereArgs: [segundoId]);
    final tercerId = await db.insert(
      tabla,
      equipo.copyWith(codigo: 'EQ-003').toMap(),
    );
    expect(tercerId, 3);
  });

  test('las solicitudes simultáneas comparten la apertura', () async {
    expect(segundaApertura, same(primeraApertura));
    expect(await segundaApertura, same(db));
  });

  for (final campo in ['codigo', 'nombre', 'categoria', 'ubicacion']) {
    test('rechaza $campo ausente, nulo o en blanco', () async {
      final valores = equipo.toMap();
      await expectLater(
        db.insert(tabla, {...valores}..remove(campo)),
        throwsA(isA<DatabaseException>()),
      );
      for (final invalido in [null, '', ' \t\n']) {
        await expectLater(
          db.insert(tabla, {...valores, campo: invalido}),
          throwsA(isA<DatabaseException>()),
        );
      }
      expect(await db.query(tabla), isEmpty);
    });
  }

  test('rechaza un código duplicado y conserva la fila original', () async {
    await db.insert(tabla, equipo.toMap());
    await expectLater(
      db.insert(tabla, equipo.copyWith(nombre: 'Otro proyector').toMap()),
      throwsA(isA<DatabaseException>()),
    );

    final filas = await db.query(tabla);
    expect(filas.single['nombre'], equipo.nombre);
  });

  test(
    'acepta los tres estados definidos y aplica Disponible por defecto',
    () async {
      for (final estado in ['Disponible', 'Prestado', 'Mantenimiento']) {
        await db.insert(
          tabla,
          equipo.copyWith(codigo: 'EQ-$estado', estado: estado).toMap(),
        );
      }
      await db.insert(tabla, equipo.toMap()..remove('estado'));

      final filas = await db.query(tabla, columns: ['estado'], orderBy: 'id');
      expect(filas.map((fila) => fila['estado']), [
        'Disponible',
        'Prestado',
        'Mantenimiento',
        'Disponible',
      ]);
    },
  );

  test('rechaza estados desconocidos y valores nulos explícitos', () async {
    for (final invalido in ['Dañado', 'disponible', '', null]) {
      await expectLater(
        db.insert(tabla, {...equipo.toMap(), 'estado': invalido}),
        throwsA(isA<DatabaseException>()),
      );
    }
    expect(await db.query(tabla), isEmpty);
  });
}
