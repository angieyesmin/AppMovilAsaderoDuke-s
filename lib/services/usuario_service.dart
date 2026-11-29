import '../models/usuario.dart';
import 'api_service.dart';
import 'auth_service.dart';

class UsuarioService {
  // Obtener token de la sesión.
  static String _obtenerToken() {
    final token = AuthService.token;

    if (token == null || token.isEmpty) {
      throw Exception(
        'Debes iniciar sesión.',
      );
    }

    return token;
  }

  // Consultar perfil.
  static Future<Usuario> obtenerPerfil() async {
    final token = _obtenerToken();

    final respuesta = await ApiService.get(
      '/api/usuarios/perfil',
      token: token,
    );

    if (respuesta is! Map ||
        respuesta['usuario'] is! Map) {
      throw Exception(
        'No se pudo obtener el perfil.',
      );
    }

    return Usuario.fromJson(
      Map<String, dynamic>.from(
        respuesta['usuario'] as Map,
      ),
    );
  }

  // Actualizar perfil.
  static Future<Usuario> actualizarPerfil({
    required String nombreCompleto,
    required String nombreUsuario,
    required String correo,
    String? telefono,
  }) async {
    final token = _obtenerToken();

    final respuesta = await ApiService.put(
      '/api/usuarios/perfil',
      {
        'nombre_completo': nombreCompleto.trim(),
        'nombre_usuario': nombreUsuario.trim(),
        'correo': correo.trim().toLowerCase(),
        'telefono': telefono?.trim(),
      },
      token: token,
    );

    if (respuesta is! Map ||
        respuesta['usuario'] is! Map) {
      throw Exception(
        'No se pudo actualizar el perfil.',
      );
    }

    return Usuario.fromJson(
      Map<String, dynamic>.from(
        respuesta['usuario'] as Map,
      ),
    );
  }
}