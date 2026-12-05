import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:labcontrol/data/rest_equipment_repository.dart';
import 'package:labcontrol/database/database_helper.dart';
import 'package:labcontrol/models/equipo.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../server/equipment_api.dart';

void main() {
  sqfliteFfiInit();
  const equipo = Equipo(
    codigo: 'LAB-1',
    nombre: 'Microscopio óptico',
    categoria: 'Instrumento',
    ubicacion: 'Laboratorio A',
  );
  late Directory directory;
  late DatabaseHelper database;
  late HttpServer server;
  late Uri base;
  late RestEquipmentRepository client;

  Future<void> start() async {
    database = DatabaseHelper(
      factory: databaseFactoryFfi,
      databasePath: path.join(directory.path, 'labcontrol.db'),
    );
    server = await serveEquipment(database, port: 0);
    base = Uri.parse('http://127.0.0.1:${server.port}/');
    client = RestEquipmentRepository(base);
  }

  Future<void> stop() async {
    await server.close(force: true);
    await (await database.database).close();
  }

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('labcontrol_api_');
    await start();
  });
  tearDown(() async {
    await stop();
    await directory.delete(recursive: true);
  });

  test(
    'realiza CRUD por HTTP y conserva equipos al reiniciar la API',
    () async {
      expect(await client.obtenerEquipos(), isEmpty);
      final id = await client.insertarEquipo(equipo);
      final stored = (await client.obtenerEquipoPorId(id))!;
      expect(stored.nombre, equipo.nombre);
      expect(
        await client.actualizarEquipo(stored.copyWith(estado: Equipo.prestado)),
        1,
      );
      await stop();
      await start();
      expect((await client.obtenerEquipos()).single.estado, Equipo.prestado);
      expect(await client.eliminarEquipo(id), 1);
      expect(await client.obtenerEquipoPorId(id), isNull);
      expect(await client.actualizarEquipo(stored), 0);
      expect(await client.eliminarEquipo(id), 0);
      expect(await client.obtenerEquipos(), isEmpty);
    },
  );

  test('rechaza códigos duplicados sin modificar el equipo', () async {
    await client.insertarEquipo(equipo);
    await expectLater(
      client.insertarEquipo(equipo.copyWith(nombre: 'Duplicado')),
      throwsA(
        isA<EquipmentApiException>().having(
          (error) => error.status,
          'status',
          409,
        ),
      ),
    );
    expect((await client.obtenerEquipos()).single.nombre, equipo.nombre);
  });

  test('rechaza JSON y campos inválidos sin insertar registros', () async {
    final http = HttpClient();
    addTearDown(() => http.close(force: true));
    for (final body in [
      '{',
      jsonEncode({...equipo.toMap(), 'nombre': '  '}),
    ]) {
      final request = await http.postUrl(base.resolve('equipos'));
      request.headers.contentType = ContentType.json;
      request.write(body);
      final response = await request.close();
      expect(response.statusCode, 400);
      await response.drain<void>();
    }
    expect(await client.obtenerEquipos(), isEmpty);
  });

  test('gestiona préstamos y mantenimiento sin sobrescribir cambios', () async {
    final id = await client.insertarEquipo(equipo);
    expect(
      await client.cambiarEstado(id, Equipo.disponible, Equipo.prestado),
      isTrue,
    );
    expect(
      await client.cambiarEstado(id, Equipo.disponible, Equipo.mantenimiento),
      isFalse,
    );
    await expectLater(
      client.cambiarEstado(id, Equipo.prestado, Equipo.mantenimiento),
      throwsA(
        isA<EquipmentApiException>().having(
          (error) => error.status,
          'status',
          400,
        ),
      ),
    );
    expect(
      await client.cambiarEstado(id, Equipo.prestado, Equipo.disponible),
      isTrue,
    );
    expect(
      await client.cambiarEstado(id, Equipo.disponible, Equipo.mantenimiento),
      isTrue,
    );
    await stop();
    await start();
    expect((await client.obtenerEquipoPorId(id))!.estado, Equipo.mantenimiento);
    expect(
      await client.cambiarEstado(id, Equipo.mantenimiento, Equipo.disponible),
      isTrue,
    );
  });
}
