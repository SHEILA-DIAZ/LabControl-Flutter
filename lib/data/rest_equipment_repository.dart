import 'dart:convert';
import 'dart:io';

import '../models/equipo.dart';
import 'equipment_repository.dart';

class EquipmentApiException implements Exception {
  const EquipmentApiException(this.status);

  final int status;
}

class RestEquipmentRepository implements EquipmentRepository {
  RestEquipmentRepository(Uri baseUrl)
    : _baseUrl = baseUrl.path.endsWith('/')
          ? baseUrl
          : baseUrl.replace(path: '${baseUrl.path}/');

  final Uri _baseUrl;

  Future<Object?> _request(
    String method, {
    int? id,
    Map<String, Object?>? data,
  }) async {
    const timeout = Duration(seconds: 10);
    final client = HttpClient()..connectionTimeout = timeout;
    try {
      return await (() async {
        final uri = _baseUrl.resolve(id == null ? 'equipos' : 'equipos/$id');
        final request = await client.openUrl(method, uri);
        request.headers.set(HttpHeaders.acceptHeader, 'application/json');
        if (data != null) {
          request.headers.contentType = ContentType.json;
          request.add(utf8.encode(jsonEncode(data)));
        }
        final response = await request.close();
        final body = await utf8.decoder.bind(response).join();
        if (response.statusCode < 200 || response.statusCode >= 300) {
          throw EquipmentApiException(response.statusCode);
        }
        return body.isEmpty ? null : jsonDecode(body);
      })().timeout(timeout);
    } finally {
      client.close(force: true);
    }
  }

  @override
  Future<int> insertarEquipo(Equipo equipo) async {
    final data = await _request('POST', data: equipo.toMap()..remove('id'));
    return Equipo.fromMap(data as Map<String, Object?>).id!;
  }

  @override
  Future<List<Equipo>> obtenerEquipos() async {
    final data = await _request('GET') as List<Object?>;
    return data
        .map((row) => Equipo.fromMap(row as Map<String, Object?>))
        .toList();
  }

  @override
  Future<Equipo?> obtenerEquipoPorId(int id) async {
    try {
      final data = await _request('GET', id: id);
      return Equipo.fromMap(data as Map<String, Object?>);
    } on EquipmentApiException catch (error) {
      if (error.status == 404) return null;
      rethrow;
    }
  }

  Future<int> _mutate(String method, int id, {Equipo? equipo}) async {
    try {
      await _request(method, id: id, data: equipo?.toMap());
      return 1;
    } on EquipmentApiException catch (error) {
      if (error.status == 404) return 0;
      rethrow;
    }
  }

  @override
  Future<int> actualizarEquipo(Equipo equipo) => _mutate(
    'PUT',
    equipo.id ?? (throw ArgumentError.notNull('equipo.id')),
    equipo: equipo,
  );

  @override
  Future<int> eliminarEquipo(int id) => _mutate('DELETE', id);

  @override
  Future<bool> cambiarEstado(int id, String anterior, String nuevo) async {
    try {
      await _request(
        'PATCH',
        id: id,
        data: {'anterior': anterior, 'estado': nuevo},
      );
      return true;
    } on EquipmentApiException catch (error) {
      if (error.status == 409) return false;
      rethrow;
    }
  }
}
