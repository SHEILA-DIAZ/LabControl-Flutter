import 'package:path/path.dart' as path;
import 'package:sqflite_common/sqlite_api.dart';

import '../data/equipment_repository.dart';
import '../models/equipo.dart';
import 'database_factory.dart'
    if (dart.library.ui) 'database_factory_flutter.dart';

class DatabaseHelper implements EquipmentRepository {
  DatabaseHelper({this._factory, this._databasePath});

  static final instance = DatabaseHelper();
  static const nombreArchivo = 'labcontrol.db';
  static const version = 1;
  static const tablaEquipos = 'equipos';

  final DatabaseFactory? _factory;
  final String? _databasePath;
  Future<Database>? _apertura;

  Future<Database> get database =>
      _apertura ??= _abrir().onError<Object>((error, stackTrace) {
        _apertura = null;
        Error.throwWithStackTrace(error, stackTrace);
      });

  /// Deja que SQLite genere el ID y propaga los errores de restricciones.
  @override
  Future<int> insertarEquipo(Equipo equipo) async {
    final db = await database;
    final valores = equipo.toMap()..remove('id');
    return db.insert(
      tablaEquipos,
      valores,
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  @override
  Future<List<Equipo>> obtenerEquipos() async {
    final db = await database;
    final filas = await db.query(tablaEquipos, orderBy: 'id ASC');
    return filas.map(Equipo.fromMap).toList();
  }

  @override
  Future<Equipo?> obtenerEquipoPorId(int id) async {
    final db = await database;
    final filas = await db.query(
      tablaEquipos,
      where: 'id = ?',
      whereArgs: [id],
    );
    return filas.isEmpty ? null : Equipo.fromMap(filas.single);
  }

  /// Propaga los errores de restricciones sin modificar la fila existente.
  @override
  Future<int> actualizarEquipo(Equipo equipo) async {
    final id = equipo.id;
    if (id == null) {
      throw ArgumentError.notNull('equipo.id');
    }

    final db = await database;
    final valores = equipo.toMap()..remove('id');
    return db.update(
      tablaEquipos,
      valores,
      where: 'id = ?',
      whereArgs: [id],
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  @override
  Future<int> eliminarEquipo(int id) async {
    final db = await database;
    return db.delete(tablaEquipos, where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<bool> cambiarEstado(int id, String anterior, String nuevo) async {
    final db = await database;
    return await db.update(
          tablaEquipos,
          {'estado': nuevo},
          where: 'id = ? AND estado = ?',
          whereArgs: [id, anterior],
        ) ==
        1;
  }

  Future<Database> _abrir() async {
    final factory = _factory ?? defaultDatabaseFactory;
    final ruta =
        _databasePath ??
        path.join(await factory.getDatabasesPath(), nombreArchivo);

    return factory.openDatabase(
      ruta,
      options: OpenDatabaseOptions(
        version: version,
        onCreate: _crearEsquema,
        onUpgrade: _migrarEsquema,
      ),
    );
  }

  static Future<void> _crearEsquema(Database db, int version) {
    const espacios = 'char(9, 10, 11, 12, 13, 32)';

    return db.execute('''
      CREATE TABLE $tablaEquipos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        codigo TEXT NOT NULL UNIQUE CHECK (length(trim(codigo, $espacios)) > 0),
        nombre TEXT NOT NULL CHECK (length(trim(nombre, $espacios)) > 0),
        categoria TEXT NOT NULL CHECK (length(trim(categoria, $espacios)) > 0),
        estado TEXT NOT NULL DEFAULT 'Disponible'
          CHECK (estado IN ('Disponible', 'Prestado', 'Mantenimiento')),
        ubicacion TEXT NOT NULL CHECK (length(trim(ubicacion, $espacios)) > 0),
        descripcion TEXT
      );
    ''');
  }

  static Future<void> _migrarEsquema(
    Database db,
    int versionAnterior,
    int versionNueva,
  ) async {
    throw UnsupportedError(
      'No hay una migración de la versión $versionAnterior a $versionNueva.',
    );
  }
}
