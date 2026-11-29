import '../config/api_config.dart';
import 'api_service.dart';

class AuthService {
  // ==========================================
  // CONFIGURACIÓN DEL BACKEND
  // ==========================================

  static String get baseUrl => ApiConfig.baseUrl;

  // ==========================================
  // DATOS DE LA SESIÓN
  // ==========================================

  static String? _token;

  static Map<String, dynamic>? _usuario;

  static String? get token => _token;

  static Map<String, dynamic>? get usuario => _usuario;

  static bool get sesionActiva =>
      _token != null && _usuario != null;

  // ==========================================
  // DATOS DEL USUARIO AUTENTICADO
  // ==========================================

  static int? get idUsuario =>
      int.tryParse(
        _usuario?['id_usuario']?.toString() ?? '',
      );

  static String get nombreCompleto =>
      _usuario?['nombre_completo']?.toString() ?? '';

  static String get nombreUsuario =>
      _usuario?['nombre_usuario']?.toString() ?? '';

  static String get correo =>
      _usuario?['correo']?.toString() ?? '';

  static String get telefono =>
      _usuario?['telefono']?.toString() ?? '';

  static String get rol =>
      _usuario?['rol']?.toString() ?? '';

  // ==========================================
  // REGISTRAR USUARIO
  // ==========================================

  static Future<Map<String, dynamic>> registrar({
    required String nombreCompleto,
    required String nombreUsuario,
    required String correo,
    required String password,
    String? telefono,
  }) async {

    final data = await ApiService.post(
      '/api/auth/registro',
      {
        'nombreCompleto': nombreCompleto.trim(),
        'nombreUsuario': nombreUsuario.trim(),
        'correo': correo.trim(),
        'password': password,
        'telefono': telefono?.trim(),
      },
    );

    if (data is! Map<String, dynamic>) {
      throw Exception(
        'Respuesta inválida al registrar usuario.',
      );
    }

    return data;
  }

  // ==========================================
  // INICIAR SESIÓN
  // ==========================================

  static Future<Map<String, dynamic>> iniciarSesion({
    required String identificador,
    required String password,
  }) async {

    // Limpiar cualquier sesión anterior.
    cerrarSesion();

    final data = await ApiService.post(
      '/api/auth/login',
      {
        'identificador': identificador.trim(),
        'password': password,
      },
    );

    if (data is! Map<String, dynamic>) {
      throw Exception(
        'Respuesta inválida del servidor.',
      );
    }

    final tokenRecibido = data['token'];

    final usuarioRecibido = data['usuario'];

    if (tokenRecibido is! String ||
        tokenRecibido.isEmpty ||
        usuarioRecibido is! Map<String, dynamic>) {
      throw Exception(
        'El servidor no devolvió una sesión válida.',
      );
    }

    // Guardar token JWT.
    _token = tokenRecibido;

    // Guardar información del usuario.
    _usuario = usuarioRecibido;

    return data;
  }

  // ==========================================
  // OBTENER PERFIL DEL USUARIO
  // ==========================================

  static Future<Map<String, dynamic>> obtenerPerfil() async {

    final tokenActual = _token;

    if (tokenActual == null) {
      throw Exception(
        'Debes iniciar sesión.',
      );
    }

    try {

      final data = await ApiService.get(
        '/api/auth/perfil',
        token: tokenActual,
      );

      if (_token != tokenActual) {
        throw Exception(
          'La sesión ha cambiado.',
        );
      }

      if (data is! Map<String, dynamic>) {
        throw Exception(
          'Respuesta inválida del perfil.',
        );
      }

      final datosUsuario = data['usuario'];

      if (datosUsuario is! Map<String, dynamic>) {
        throw Exception(
          'No se recibió la información del usuario.',
        );
      }

      // Actualizar los datos de la sesión.
      _usuario = datosUsuario;

      return datosUsuario;

    } on ApiException catch (error) {

      if (_token != tokenActual) {
        throw Exception(
          'La sesión ha cambiado.',
        );
      }

      if (error.statusCode == 401) {
        cerrarSesion();

        throw Exception(
          'Tu sesión ha expirado. Inicia sesión nuevamente.',
        );
      }

      rethrow;
    }
  }

  // ==========================================
  // CERRAR SESIÓN
  // ==========================================

  static void cerrarSesion() {
    _token = null;
    _usuario = null;
  }
}