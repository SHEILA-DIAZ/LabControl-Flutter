import 'package:flutter_test/flutter_test.dart';
import 'package:labcontrol/models/equipo.dart';

void main() {
  const equipo = Equipo(
    codigo: 'EQ-001',
    nombre: 'Laptop de laboratorio',
    categoria: 'Laptop',
    ubicacion: 'Laboratorio 1',
    descripcion: 'Incluye cargador',
  );

  test('toMap convierte los campos y omite el ID de un equipo nuevo', () {
    expect(equipo.toMap(), {
      'codigo': 'EQ-001',
      'nombre': 'Laptop de laboratorio',
      'categoria': 'Laptop',
      'estado': 'Disponible',
      'ubicacion': 'Laboratorio 1',
      'descripcion': 'Incluye cargador',
    });
  });

  test('fromMap lee el ID asignado y una descripción nula', () {
    final fila = {...equipo.toMap(), 'id': 7, 'descripcion': null};
    final guardado = Equipo.fromMap(fila);

    expect(guardado.id, 7);
    expect(guardado.descripcion, isNull);
    expect(guardado.toMap(), fila);
  });

  test('fromMap informa datos incompatibles con el modelo', () {
    final fila = equipo.toMap();
    expect(() => Equipo.fromMap({...fila, 'id': '7'}), throwsFormatException);
    expect(
      () => Equipo.fromMap({...fila, 'nombre': null}),
      throwsFormatException,
    );
    expect(
      () => Equipo.fromMap({...fila, 'estado': 'Dañado'}),
      throwsFormatException,
    );
  });

  test(
    'copyWith conserva el ID y permite modificar o borrar la descripción',
    () {
      final guardado = Equipo.fromMap({...equipo.toMap(), 'id': 7});
      final copia = guardado.copyWith(
        estado: Equipo.prestado,
        descripcion: 'Con estuche',
      );

      expect(copia.toMap(), {
        ...guardado.toMap(),
        'estado': 'Prestado',
        'descripcion': 'Con estuche',
      });
      expect(guardado.estado, Equipo.disponible);
      expect(guardado.copyWith().descripcion, guardado.descripcion);
      expect(copia.copyWith(limpiarDescripcion: true).descripcion, isNull);
    },
  );
}
