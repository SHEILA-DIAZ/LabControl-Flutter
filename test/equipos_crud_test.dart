import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:labcontrol/database/database_helper.dart';
import 'package:labcontrol/models/equipo.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  const equipo = Equipo(
    codigo: 'EQ-001',
    nombre: 'Proyector',
    categoria: 'Proyector',
    ubicacion: 'Laboratorio 1',
    descripcion: 'Incluye control remoto',
  );
  final errorSqlite = isA<DatabaseException>();
  final codigoDuplicado = errorSqlite.having(
    (error) => error.isUniqueConstraintError('equipos.codigo'),
    'restricción de código único',
    isTrue,
  );

  setUpAll(sqfliteFfiInit);

  group('CRUD de equipos', () {
    late DatabaseHelper helper;

    setUp(() async {
      helper = DatabaseHelper(
        factory: databaseFactoryFfi,
        databasePath: inMemoryDatabasePath,
      );
      final db = await helper.database;
      addTearDown(db.close);
    });

    test('inserta un equipo con un ID generado por SQLite', () async {
      final id = await helper.insertarEquipo(equipo);
      final segundoId = await helper.insertarEquipo(
        Equipo.fromMap({...equipo.toMap(), 'id': 70, 'codigo': 'EQ-002'}),
      );

      expect(id, 1);
      expect(segundoId, 2);
      expect((await helper.obtenerEquipoPorId(id))?.toMap(), {
        ...equipo.toMap(),
        'id': id,
      });
    });

    test('devuelve todos los equipos ordenados por ID', () async {
      expect(await helper.obtenerEquipos(), isEmpty);
      final primero = await helper.insertarEquipo(
        equipo.copyWith(codigo: 'EQ-002'),
      );
      final segundo = await helper.insertarEquipo(equipo);

      final equipos = await helper.obtenerEquipos();
      expect(equipos.map((equipo) => equipo.id), [primero, segundo]);
      expect(equipos.map((equipo) => equipo.codigo), ['EQ-002', 'EQ-001']);
    });

    test('consulta únicamente el equipo correspondiente al ID', () async {
      await helper.insertarEquipo(equipo.copyWith(codigo: 'EQ-002'));
      final id = await helper.insertarEquipo(equipo);

      expect((await helper.obtenerEquipoPorId(id))?.toMap(), {
        ...equipo.toMap(),
        'id': id,
      });
    });

    test('devuelve null al consultar un ID inexistente', () async {
      final id = await helper.insertarEquipo(equipo);
      expect(await helper.obtenerEquipoPorId(id + 1), isNull);
    });

    test('actualiza los campos y conserva el ID y las otras filas', () async {
      final id = await helper.insertarEquipo(equipo);
      final otroId = await helper.insertarEquipo(
        equipo.copyWith(codigo: 'EQ-002'),
      );
      final original = (await helper.obtenerEquipoPorId(id))!;
      final otro = (await helper.obtenerEquipoPorId(otroId))!;
      final actualizado = original.copyWith(
        codigo: "EQ-'003",
        nombre: "Multímetro de O'Brien",
        categoria: 'Instrumento',
        ubicacion: 'Laboratorio 2',
        estado: Equipo.mantenimiento,
        limpiarDescripcion: true,
      );

      expect(await helper.actualizarEquipo(actualizado), 1);
      expect(
        (await helper.obtenerEquipoPorId(id))?.toMap(),
        actualizado.toMap(),
      );
      expect((await helper.obtenerEquipoPorId(otroId))?.toMap(), otro.toMap());
    });

    test('actualiza el estado y conserva los demás campos', () async {
      final id = await helper.insertarEquipo(equipo);
      final original = (await helper.obtenerEquipoPorId(id))!;

      expect(
        await helper.actualizarEquipo(
          original.copyWith(estado: Equipo.prestado),
        ),
        1,
      );
      expect((await helper.obtenerEquipoPorId(id))?.toMap(), {
        ...original.toMap(),
        'estado': Equipo.prestado,
      });
    });

    test(
      'rechaza una actualización sin ID y devuelve cero si no existe',
      () async {
        final id = await helper.insertarEquipo(equipo);

        await expectLater(helper.actualizarEquipo(equipo), throwsArgumentError);
        expect(
          await helper.actualizarEquipo(
            Equipo.fromMap({...equipo.toMap(), 'id': id + 1}),
          ),
          0,
        );
        expect((await helper.obtenerEquipos()).single.id, id);
      },
    );

    test('elimina solo la fila indicada y no reutiliza su ID', () async {
      final otroId = await helper.insertarEquipo(
        equipo.copyWith(codigo: 'EQ-002'),
      );
      final id = await helper.insertarEquipo(equipo);

      expect(await helper.eliminarEquipo(id), 1);
      expect(await helper.obtenerEquipoPorId(id), isNull);
      expect((await helper.obtenerEquipos()).single.id, otroId);
      expect(await helper.insertarEquipo(equipo), greaterThan(id));
    });

    test('devuelve cero al eliminar un ID inexistente', () async {
      final id = await helper.insertarEquipo(equipo);

      expect(await helper.eliminarEquipo(id + 1), 0);
      expect((await helper.obtenerEquipos()).single.id, id);
    });

    test('rechaza códigos duplicados en el alta y la actualización', () async {
      final id = await helper.insertarEquipo(equipo);
      final otroId = await helper.insertarEquipo(
        equipo.copyWith(codigo: 'EQ-002'),
      );
      final equiposOriginales = await helper.obtenerEquipos();
      final otro = (await helper.obtenerEquipoPorId(otroId))!;

      await expectLater(
        helper.insertarEquipo(equipo.copyWith(nombre: 'Duplicado')),
        throwsA(codigoDuplicado),
      );
      await expectLater(
        helper.actualizarEquipo(otro.copyWith(codigo: equipo.codigo)),
        throwsA(codigoDuplicado),
      );
      expect(
        (await helper.obtenerEquipos()).map((equipo) => equipo.toMap()),
        equiposOriginales.map((equipo) => equipo.toMap()),
      );
      expect(await helper.actualizarEquipo(equiposOriginales.first), 1);
      expect(equiposOriginales.first.id, id);
    });

    test('rechaza estados inválidos en el alta y la actualización', () async {
      final id = await helper.insertarEquipo(equipo);
      final original = (await helper.obtenerEquipoPorId(id))!;

      await expectLater(
        helper.insertarEquipo(
          equipo.copyWith(codigo: 'EQ-002', estado: 'Dañado'),
        ),
        throwsA(errorSqlite),
      );
      await expectLater(
        helper.actualizarEquipo(original.copyWith(estado: 'Dañado')),
        throwsA(errorSqlite),
      );
      expect((await helper.obtenerEquipos()).single.toMap(), original.toMap());
    });

    test('rechaza campos obligatorios vacíos o en blanco', () async {
      final id = await helper.insertarEquipo(equipo);
      final original = (await helper.obtenerEquipoPorId(id))!;

      for (final campo in ['codigo', 'nombre', 'categoria', 'ubicacion']) {
        for (final valor in ['', ' \t\n']) {
          final invalido = Equipo.fromMap({
            ...original.toMap(),
            'codigo': 'EQ-002',
            campo: valor,
          });
          await expectLater(
            helper.insertarEquipo(invalido),
            throwsA(errorSqlite),
          );
          await expectLater(
            helper.actualizarEquipo(invalido),
            throwsA(errorSqlite),
          );
        }
      }
      expect((await helper.obtenerEquipos()).single.toMap(), original.toMap());
    });
  });

  test(
    'conserva altas, cambios y bajas al reabrir un archivo SQLite',
    () async {
      final directorio = await Directory.systemTemp.createTemp(
        'labcontrol_crud_',
      );
      addTearDown(() => directorio.delete(recursive: true));
      final ruta = path.join(directorio.path, DatabaseHelper.nombreArchivo);
      final primeraConexion = DatabaseHelper(
        factory: databaseFactoryFfi,
        databasePath: ruta,
      );
      final db = await primeraConexion.database;
      late int id;
      late int eliminado;
      late Equipo actualizado;
      try {
        id = await primeraConexion.insertarEquipo(equipo);
        eliminado = await primeraConexion.insertarEquipo(
          equipo.copyWith(codigo: 'EQ-002'),
        );
        final original = (await primeraConexion.obtenerEquipoPorId(id))!;
        actualizado = original.copyWith(ubicacion: 'Laboratorio 3');
        expect(await primeraConexion.actualizarEquipo(actualizado), 1);
        expect(await primeraConexion.eliminarEquipo(eliminado), 1);
      } finally {
        await db.close();
      }

      final segundaConexion = DatabaseHelper(
        factory: databaseFactoryFfi,
        databasePath: ruta,
      );
      final dbReabierta = await segundaConexion.database;
      addTearDown(dbReabierta.close);
      expect(await segundaConexion.obtenerEquipoPorId(eliminado), isNull);
      expect(
        (await segundaConexion.obtenerEquipos()).single.toMap(),
        actualizado.toMap(),
      );
    },
  );
}
