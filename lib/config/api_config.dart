
import 'package:flutter/foundation.dart';

class ApiConfig {
  // ==========================================
  // DIRECCIÓN DEL BACKEND
  // ==========================================

  static String get baseUrl {
    // Chrome y Edge
    if (kIsWeb) {
      return 'http://localhost:3000';
    }

    // Emulador Android
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000';
    }

    // Windows
    return 'http://127.0.0.1:3000';
  }

  // ==========================================
  // CONFIGURACIÓN GENERAL
  // ==========================================

  static const Duration timeout = Duration(seconds: 15);

  // ==========================================
  // RUTAS DE LA API
  // ==========================================

  static String get auth => '$baseUrl/api/auth';

  static String get categorias => '$baseUrl/api/categorias';

  static String get productos => '$baseUrl/api/productos';

  static String get usuarios => '$baseUrl/api/usuarios';

  static String get pedidos => '$baseUrl/api/pedidos';

  static String get promociones => '$baseUrl/api/promociones';
}
