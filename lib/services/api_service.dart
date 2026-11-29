import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';

class ApiService {
  // ==========================================
  // DIRECCIÓN DEL SERVIDOR
  // ==========================================

  static String get baseUrl => ApiConfig.baseUrl;

  // ==========================================
  // ENCABEZADOS HTTP
  // ==========================================

  static Map<String, String> headers({
    String? token,
  }) {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',

      if (token != null && token.isNotEmpty)
        'Authorization': 'Bearer $token',
    };
  }

  // ==========================================
  // PETICIÓN GET
  // ==========================================

  static Future<dynamic> get(
    String endpoint, {
    String? token,
  }) async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl$endpoint'),
            headers: headers(token: token),
          )
          .timeout(ApiConfig.timeout);

      return procesarRespuesta(response);

    } on TimeoutException {
      throw Exception(
        'El servidor no responde. Verifica que el backend esté ejecutándose.',
      );
    } on http.ClientException {
      throw Exception(
        'No se pudo establecer conexión con el servidor.',
      );
    }
  }

  // ==========================================
  // PETICIÓN POST
  // ==========================================

  static Future<dynamic> post(
    String endpoint,
    Map<String, dynamic> body, {
    String? token,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl$endpoint'),
            headers: headers(token: token),
            body: jsonEncode(body),
          )
          .timeout(ApiConfig.timeout);

      return procesarRespuesta(response);

    } on TimeoutException {
      throw Exception(
        'El servidor tardó demasiado en responder.',
      );
    } on http.ClientException {
      throw Exception(
        'No se pudo conectar con el backend.',
      );
    }
  }

  // ==========================================
  // PETICIÓN PUT
  // ==========================================

  static Future<dynamic> put(
    String endpoint,
    Map<String, dynamic> body, {
    String? token,
  }) async {
    try {
      final response = await http
          .put(
            Uri.parse('$baseUrl$endpoint'),
            headers: headers(token: token),
            body: jsonEncode(body),
          )
          .timeout(ApiConfig.timeout);

      return procesarRespuesta(response);

    } on TimeoutException {
      throw Exception(
        'El servidor tardó demasiado en responder.',
      );
    } on http.ClientException {
      throw Exception(
        'No se pudo conectar con el backend.',
      );
    }
  }

  // ==========================================
  // PETICIÓN DELETE
  // ==========================================

  static Future<dynamic> delete(
    String endpoint, {
    String? token,
  }) async {
    try {
      final response = await http
          .delete(
            Uri.parse('$baseUrl$endpoint'),
            headers: headers(token: token),
          )
          .timeout(ApiConfig.timeout);

      return procesarRespuesta(response);

    } on TimeoutException {
      throw Exception(
        'El servidor tardó demasiado en responder.',
      );
    } on http.ClientException {
      throw Exception(
        'No se pudo conectar con el backend.',
      );
    }
  }

  // ==========================================
  // PROCESAR RESPUESTAS DEL BACKEND
  // ==========================================

  static dynamic procesarRespuesta(
    http.Response response,
  ) {
    dynamic data;

    if (response.body.isNotEmpty) {
      try {
        data = jsonDecode(
          utf8.decode(response.bodyBytes),
        );
      } on FormatException {
        throw Exception(
          'El servidor devolvió una respuesta inválida '
          '(${response.statusCode}).',
        );
      }
    }

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return data;
    }

    String mensaje =
        'Error del servidor (${response.statusCode}).';

    if (data is Map && data['mensaje'] != null) {
      mensaje = data['mensaje'].toString();
    }

    throw ApiException(
      mensaje,
      response.statusCode,
    );
  }
}

// ==========================================
// EXCEPCIONES DE LA API
// ==========================================

class ApiException implements Exception {
  final String mensaje;
  final int statusCode;

  const ApiException(
    this.mensaje,
    this.statusCode,
  );

  @override
  String toString() => mensaje;
}