import '../models/equipo.dart';

abstract interface class EquipmentRepository {
  Future<int> insertarEquipo(Equipo equipo);
  Future<List<Equipo>> obtenerEquipos();
  Future<Equipo?> obtenerEquipoPorId(int id);
  Future<int> actualizarEquipo(Equipo equipo);
  Future<int> eliminarEquipo(int id);
  Future<bool> cambiarEstado(int id, String anterior, String nuevo);
}
