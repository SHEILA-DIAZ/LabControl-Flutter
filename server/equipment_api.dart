import 'dart:convert';
import 'dart:io';

import 'package:labcontrol/data/equipment_repository.dart';
import 'package:labcontrol/models/equipo.dart';
import 'package:sqflite_common/sqlite_api.dart';

Future<HttpServer> serveEquipment(
  EquipmentRepository repository, {
  required int port,
}) async {
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, port);
  server.listen((request) => _handle(request, repository));
  return server;
}

Future<void> _handle(
  HttpRequest request,
  EquipmentRepository repository,
) async {
  final response = request.response;
  void send(int status, [Object? data]) {
    response.statusCode = status;
    if (data != null) {
      response.headers.contentType = ContentType.json;
      response.write(jsonEncode(data));
    }
  }

  try {
    final route = RegExp(r'^/equipos(?:/([1-9][0-9]*))?$')
        .firstMatch(request.uri.path);
    final rawId = route?.group(1);
    final id = rawId == null ? null : int.tryParse(rawId);
    if (route == null || (rawId != null && id == null)) {
      send(404, {'error': 'Ruta desconocida'});
      return;
    }
    final allowed = id == null ? 'GET, POST' : 'GET, PUT, PATCH, DELETE';
    if (!allowed.split(', ').contains(request.method)) {
      response.headers.set(HttpHeaders.allowHeader, allowed);
      send(405, {'error': 'Método no permitido'});
      return;
    }
    switch (request.method) {
      case 'GET':
        if (id == null) {
          final equipos = await repository.obtenerEquipos();
          send(200, equipos.map((equipo) => equipo.toMap()).toList());
        } else {
          final equipo = await repository.obtenerEquipoPorId(id);
          if (equipo == null) {
            send(404, {'error': 'Equipo inexistente'});
          } else {
            send(200, equipo.toMap());
          }
        }
      case 'POST':
        final equipo = await _readEquipment(request);
        final newId = await repository.insertarEquipo(equipo);
        response.headers.set(HttpHeaders.locationHeader, '/equipos/$newId');
        send(201, {...equipo.toMap(), 'id': newId});
      case 'PUT':
        final equipo = await _readEquipment(request, id: id);
        final count = await repository.actualizarEquipo(equipo);
        send(
          count == 0 ? 404 : 200,
          count == 0 ? {'error': 'Equipo inexistente'} : equipo.toMap(),
        );
      case 'PATCH':
        final data = await _readJson(request);
        final previous = data['anterior'];
        final next = data['estado'];
        if (previous is! String ||
            next is! String ||
            !Equipo.estados.contains(previous) ||
            !Equipo.estados.contains(next) ||
            previous == next ||
            (previous != Equipo.disponible && next != Equipo.disponible)) {
          throw const FormatException();
        }
        final changed = await repository.cambiarEstado(id!, previous, next);
        send(
          changed ? 204 : 409,
          changed ? null : {'error': 'El equipo cambió. Actualiza el detalle.'},
        );
      case 'DELETE':
        final count = await repository.eliminarEquipo(id!);
        send(
          count == 0 ? 404 : 204,
          count == 0 ? {'error': 'Equipo inexistente'} : null,
        );
    }
  } on FormatException {
    send(400, {'error': 'Datos de equipo inválidos'});
  } on DatabaseException catch (error) {
    if (error.isUniqueConstraintError('equipos.codigo')) {
      send(409, {'error': 'Ya existe un equipo con este código'});
    } else {
      stderr.writeln(error);
      send(500, {'error': 'No se pudo acceder al inventario'});
    }
  } catch (error) {
    stderr.writeln(error);
    send(500, {'error': 'No se pudo procesar la solicitud'});
  } finally {
    await response.close();
  }
}

Future<Equipo> _readEquipment(HttpRequest request, {int? id}) async {
  final data = await _readJson(request);
  for (final key in ['codigo', 'nombre', 'categoria', 'ubicacion']) {
    final value = data[key];
    if (value is! String || value.trim().isEmpty) throw const FormatException();
    data[key] = value.trim();
  }
  return Equipo.fromMap({'estado': Equipo.disponible, ...data, 'id': id});
}

Future<Map<String, Object?>> _readJson(HttpRequest request) async {
  final bytes = <int>[];
  await for (final chunk in request.timeout(const Duration(seconds: 10))) {
    if (bytes.length + chunk.length > 65536) {
      throw const FormatException('Cuerpo demasiado grande');
    }
    bytes.addAll(chunk);
  }
  final data = jsonDecode(utf8.decode(bytes));
  if (data is! Map<String, Object?>) throw const FormatException();
  return data;
}
