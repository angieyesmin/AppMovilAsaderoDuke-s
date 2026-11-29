class Usuario {
  final int idUsuario;
  final String nombreCompleto;
  final String nombreUsuario;
  final String correo;
  final String? telefono;
  final String rol;
  final String estado;
  final DateTime? fechaCreacion;

  const Usuario({
    required this.idUsuario,
    required this.nombreCompleto,
    required this.nombreUsuario,
    required this.correo,
    this.telefono,
    required this.rol,
    required this.estado,
    this.fechaCreacion,
  });

  // Convertir respuesta JSON a Usuario.
  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      idUsuario: int.parse(
        json['id_usuario'].toString(),
      ),
      nombreCompleto:
          json['nombre_completo']?.toString() ?? '',
      nombreUsuario:
          json['nombre_usuario']?.toString() ?? '',
      correo:
          json['correo']?.toString() ?? '',
      telefono:
          json['telefono']?.toString(),
      rol:
          json['rol']?.toString() ?? '',
      estado:
          json['estado']?.toString() ?? '',
      fechaCreacion: DateTime.tryParse(
        json['fecha_creacion']?.toString() ?? '',
      ),
    );
  }

  // Convertir Usuario a JSON.
  Map<String, dynamic> toJson() {
    return {
      'id_usuario': idUsuario,
      'nombre_completo': nombreCompleto,
      'nombre_usuario': nombreUsuario,
      'correo': correo,
      'telefono': telefono,
      'rol': rol,
      'estado': estado,
      'fecha_creacion':
          fechaCreacion?.toIso8601String(),
    };
  }

  // Verificar si la cuenta está activa.
  bool get activo =>
      estado.toLowerCase() == 'activo';

  // Verificar si es cliente.
  bool get esCliente =>
      rol.toLowerCase() == 'cliente';

  // Obtener iniciales para el perfil.
  String get iniciales {
    final partes = nombreCompleto
        .trim()
        .split(RegExp(r'\s+'))
        .where((parte) => parte.isNotEmpty)
        .toList();

    if (partes.isEmpty) {
      return 'U';
    }

    if (partes.length == 1) {
      return partes.first[0].toUpperCase();
    }

    return (
      partes.first[0] + partes.last[0]
    ).toUpperCase();
  }
}