class Equipo {
  static const disponible = 'Disponible';
  static const prestado = 'Prestado';
  static const mantenimiento = 'Mantenimiento';
  static const estados = [disponible, prestado, mantenimiento];
  static const categoriasSugeridas = [
    'Laptop',
    'Computadora',
    'Proyector',
    'Herramienta',
    'Instrumento',
    'Otro',
  ];

  const Equipo({
    this.id,
    required this.codigo,
    required this.nombre,
    required this.categoria,
    this.estado = disponible,
    required this.ubicacion,
    this.descripcion,
  });

  final int? id;
  final String codigo;
  final String nombre;
  final String categoria;
  final String estado;
  final String ubicacion;
  final String? descripcion;

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'codigo': codigo,
    'nombre': nombre,
    'categoria': categoria,
    'estado': estado,
    'ubicacion': ubicacion,
    'descripcion': descripcion,
  };

  factory Equipo.fromMap(Map<String, Object?> map) {
    T leer<T>(String campo) {
      final valor = map[campo];
      if (valor is T) return valor;
      throw FormatException('Tipo inválido para el campo "$campo".');
    }

    final estado = leer<String>('estado');
    if (!estados.contains(estado)) {
      throw const FormatException('Estado de equipo inválido.');
    }

    return Equipo(
      id: leer<int?>('id'),
      codigo: leer<String>('codigo'),
      nombre: leer<String>('nombre'),
      categoria: leer<String>('categoria'),
      estado: estado,
      ubicacion: leer<String>('ubicacion'),
      descripcion: leer<String?>('descripcion'),
    );
  }

  Equipo copyWith({
    String? codigo,
    String? nombre,
    String? categoria,
    String? estado,
    String? ubicacion,
    String? descripcion,
    bool limpiarDescripcion = false,
  }) => Equipo(
    id: id,
    codigo: codigo ?? this.codigo,
    nombre: nombre ?? this.nombre,
    categoria: categoria ?? this.categoria,
    estado: estado ?? this.estado,
    ubicacion: ubicacion ?? this.ubicacion,
    descripcion: limpiarDescripcion ? null : descripcion ?? this.descripcion,
  );
}
