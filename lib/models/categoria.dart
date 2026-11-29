class Categoria{
  final int idCategoria;
  final String nombre;
  final String descripcion;
  final String estado;

  const Categoria({
    required this.idCategoria,
    required this.nombre,
    required this.descripcion,
    required this.estado,
  });

  // Convertir los datos de PostgreSQL a Flutter.
  factory Categoria.fromJson(Map<String, dynamic> json) {
    return Categoria(
      idCategoria: int.parse(
        json['id_categoria'].toString(),
      ),
      nombre: json['nombre']?.toString() ?? '',
      descripcion: json['descripcion']?.toString() ?? '',
      estado: json['estado']?.toString() ?? '',
    );
  }

  // Convertir el modelo a JSON.
  Map<String, dynamic> toJson() {
    return {
      'id_categoria': idCategoria,
      'nombre': nombre,
      'descripcion': descripcion,
      'estado': estado,
    };
  }

  // Verificar si la categoría está activa.
  bool get activa => estado.toLowerCase() == 'activo';
}