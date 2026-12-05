import 'dart:io';

import 'package:labcontrol/database/database_helper.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'equipment_api.dart';

Future<void> main(List<String> args) async {
  final port = args.isEmpty ? 8080 : int.parse(args.first);
  final file = File(args.length < 2 ? 'data/labcontrol.db' : args[1]).absolute;
  await file.parent.create(recursive: true);
  sqfliteFfiInit();
  final database = DatabaseHelper(
    factory: databaseFactoryFfi,
    databasePath: file.path,
  );
  await database.database;
  final server = await serveEquipment(database, port: port);
  stdout.writeln('API LabControl en http://127.0.0.1:${server.port}/equipos');
}
